// SPDX-FileCopyrightText: 2026 Nemo Mobile contributors
// SPDX-License-Identifier: LGPL-2.0-or-later

#ifndef FAKEBACKEND_H
#define FAKEBACKEND_H

#include <QObject>
#include <QStringList>
#include <glacierpmbackend.h>

// A backend that answers searches and package requests only when the test calls answerSearch() or answerPackage()
class FakeBackend : public GlacierPMBackend {
    Q_OBJECT
    Q_INTERFACES(GlacierPMBackend)
    Q_PLUGIN_METADATA(IID "GlacierPackageManager.Backend")
    Q_PROPERTY(QStringList searches MEMBER m_searches)
    Q_PROPERTY(QStringList packages MEMBER m_packages)

public:
    QString backendId() const override;
    bool enabled() override;
    void install(QString packageName) override;
    void installFromLocalFile(QString patch) override;
    void remove(QString packageName) override;
    void upgrade(QString packageName) override;
    void update() override;
    void searchPackages(const QString& name) override;
    void getPackage(const QString& name) override;

    // Emits the result of a search: one package named after the query
    Q_INVOKABLE void answerSearch(const QString& name);
    // Emits the package with this name
    Q_INVOKABLE void answerPackage(const QString& name);

private:
    QStringList m_searches;
    QStringList m_packages;
};

#endif // FAKEBACKEND_H
