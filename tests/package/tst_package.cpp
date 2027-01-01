// SPDX-License-Identifier: LGPL-2.0-or-later

#include "database.h"

#include <QPluginLoader>
#include <QSignalSpy>
#include <QtTest>

// DataBase::getPackage with the fake backend of tests/search (GLACIER_PM_BACKEND_DIR)
class TestPackage : public QObject {
    Q_OBJECT

private slots:
    void initTestCase();
    void init();
    void onePackage();
    void eachRequestGetsItsPackage();

private:
    QStringList resultNames(const QSignalSpy& spy) const;

    QPluginLoader m_loader;
    QObject* m_backend = nullptr;
};

void TestPackage::initTestCase()
{
    m_loader.setFileName(qEnvironmentVariable("GLACIER_PM_BACKEND_DIR") + QStringLiteral("/rpm.so"));
    m_backend = m_loader.instance();
    QVERIFY2(m_backend, qPrintable(m_loader.errorString()));
}

void TestPackage::init()
{
    m_backend->setProperty("packages", QStringList());
}

QStringList TestPackage::resultNames(const QSignalSpy& spy) const
{
    QStringList names;
    for (const QList<QVariant>& arguments : spy) {
        names.append(arguments.at(0).value<GlacierPackage>().name);
    }
    return names;
}

void TestPackage::onePackage()
{
    DataBase database;
    QSignalSpy spy(&database, &DataBase::getPackageReady);

    database.getPackage(QStringLiteral("vim"));
    QCOMPARE(m_backend->property("packages").toStringList(), QStringList { QStringLiteral("vim") });
    QMetaObject::invokeMethod(m_backend, "answerPackage", Q_ARG(QString, QStringLiteral("vim")));

    QCOMPARE(resultNames(spy), QStringList { QStringLiteral("vim") });
}

// A second request before the backend answers the first: each one gets its own package
void TestPackage::eachRequestGetsItsPackage()
{
    DataBase database;
    QSignalSpy spy(&database, &DataBase::getPackageReady);

    database.getPackage(QStringLiteral("vim"));
    database.getPackage(QStringLiteral("nano"), QStringLiteral("fake"));

    // The backend answers its requests in order
    int answered = 0;
    while (answered < m_backend->property("packages").toStringList().size()) {
        const QString name = m_backend->property("packages").toStringList().at(answered);
        QMetaObject::invokeMethod(m_backend, "answerPackage", Q_ARG(QString, name));
        answered++;
    }

    QCOMPARE(resultNames(spy), (QStringList { QStringLiteral("vim"), QStringLiteral("nano") }));
}

QTEST_GUILESS_MAIN(TestPackage)

#include "tst_package.moc"
