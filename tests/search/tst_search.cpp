// SPDX-FileCopyrightText: 2026 Nemo Mobile contributors
// SPDX-License-Identifier: LGPL-2.0-or-later

#include "database.h"

#include <QPluginLoader>
#include <QSignalSpy>
#include <QtTest>

// DataBase::searchPackages with a fake backend (GLACIER_PM_BACKEND_DIR) that answers when the test says so
class TestSearch : public QObject {
    Q_OBJECT

private slots:
    void initTestCase();
    void init();
    void oneQuery();
    void typingShowsOnlyTheLastQuery();

private:
    QString resultName(const QSignalSpy& spy, int index) const;

    QPluginLoader m_loader;
    QObject* m_backend = nullptr;
};

void TestSearch::initTestCase()
{
    m_loader.setFileName(qEnvironmentVariable("GLACIER_PM_BACKEND_DIR") + QStringLiteral("/rpm.so"));
    m_backend = m_loader.instance();
    QVERIFY2(m_backend, qPrintable(m_loader.errorString()));
}

void TestSearch::init()
{
    m_backend->setProperty("searches", QStringList());
}

QString TestSearch::resultName(const QSignalSpy& spy, int index) const
{
    const QVariantList packages = spy.at(index).at(0).toList();
    if (packages.size() != 1) {
        return QString();
    }
    return packages.first().value<GlacierPackage>().name;
}

void TestSearch::oneQuery()
{
    DataBase database;
    QSignalSpy spy(&database, &DataBase::searchPackagesReady);

    database.searchPackages(QStringLiteral("vim"));
    QCOMPARE(m_backend->property("searches").toStringList(), QStringList { QStringLiteral("vim") });
    QMetaObject::invokeMethod(m_backend, "answerSearch", Q_ARG(QString, QStringLiteral("vim")));

    QCOMPARE(spy.count(), 1);
    QCOMPARE(resultName(spy, 0), QStringLiteral("vim"));
}

// Each keystroke starts a search; the backend answers "w" while the user types on
void TestSearch::typingShowsOnlyTheLastQuery()
{
    DataBase database;
    QSignalSpy spy(&database, &DataBase::searchPackagesReady);

    const QString text = QStringLiteral("wordle");
    for (int i = 1; i <= text.size(); i++) {
        database.searchPackages(text.left(i));
    }
    QMetaObject::invokeMethod(m_backend, "answerSearch", Q_ARG(QString, QStringLiteral("w")));
    QCOMPARE(spy.count(), 0);

    // The backend answers its other searches in order
    const QStringList searches = m_backend->property("searches").toStringList();
    QCOMPARE(searches.first(), QStringLiteral("w"));
    QCOMPARE(searches.last(), text);
    for (int i = 1; i < searches.size(); i++) {
        QMetaObject::invokeMethod(m_backend, "answerSearch", Q_ARG(QString, searches.at(i)));
    }

    QCOMPARE(spy.count(), 1);
    QCOMPARE(resultName(spy, 0), text);
}

QTEST_GUILESS_MAIN(TestSearch)

#include "tst_search.moc"
