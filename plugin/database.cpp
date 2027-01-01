/*
 * Copyright (C) 2025 Chupligin Sergey <neochapay@gmail.com>
 *
 * This library is free software; you can redistribute it and/or
 * modify it under the terms of the GNU Library General Public
 * License as published by the Free Software Foundation; either
 * version 2 of the License, or (at your option) any later version.
 *
 * This library is distributed in the hope that it will be useful,
 * but WITHOUT ANY WARRANTY; without even the implied warranty of
 * MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the GNU
 * Library General Public License for more details.
 *
 * You should have received a copy of the GNU Library General Public License
 * along with this library; see the file COPYING.LIB.  If not, write to
 * the Free Software Foundation, Inc., 51 Franklin Street, Fifth Floor,
 * Boston, MA 02110-1301, USA.
 */

#include "database.h"
#include "glacierpmmanager.h"
#include "packagemanagerdbus.h"

#include <QDebug>
#include <QFileInfo>

DataBase::DataBase(QObject* parent)
    : QObject { parent }
{
    qRegisterMetaType<GlacierPackage>("GlacierPackage");
    qRegisterMetaType<GlacierRepo>("GlacierRepo");
    GlacierPMManager* manager = new GlacierPMManager(this);
    m_backends = manager->backends();
    if (m_backends.isEmpty()) {
        qWarning() << "Cannot load package manager backend";
        return;
    }

    for (GlacierPMBackend* backend : m_backends) {
        connect(backend, &GlacierPMBackend::dbRefreshed, this, [this]() {
            emit dbRefreshed();
            if (m_transactionActiveCount > 0) {
                m_transactionActiveCount--;
                if (m_transactionActiveCount == 0) {
                    setDbusInitiated(false);
                    emit transactionFinished();
                }
            }
        });
        connect(backend, &GlacierPMBackend::searchPackagesReady, this, &DataBase::onSearchPackagesReady);
        connect(backend, &GlacierPMBackend::emitAction, this, &DataBase::emitAction);
        connect(backend, &GlacierPMBackend::emitActionProgress, this, &DataBase::emitActionProgress);
    }

    PackageManagerDBus* dbus = new PackageManagerDBus(this, this);
    connect(dbus, &PackageManagerDBus::ShowUpdatesRequested, this, &DataBase::showUpdatesRequested);
}

DataBase::~DataBase() = default;

void DataBase::setDbusInitiated(bool v)
{
    if (m_dbusInitiated == v) {
        return;
    }
    m_dbusInitiated = v;
    emit dbusInitiatedChanged();
}

QStringList DataBase::backendIds() const
{
    QStringList ids;
    for (GlacierPMBackend* backend : m_backends) {
        ids.append(backend->backendId());
    }
    return ids;
}

GlacierPMBackend* DataBase::backendForRepo(const QString& repo) const
{
    if (repo.isEmpty()) {
        if (m_backends.size() == 1) {
            return m_backends.first();
        }
        return nullptr;
    }
    for (GlacierPMBackend* backend : m_backends) {
        if (backend->backendId() == repo) {
            return backend;
        }
    }
    return nullptr;
}

void DataBase::searchPackages(const QString& name)
{
    if (m_backends.isEmpty()) {
        emit searchPackagesReady(QVariantList());
        return;
    }
    // One search at a time: a query typed meanwhile waits, and only the newest one runs next
    if (m_searchPending > 0) {
        m_searchQueued = name;
        m_hasQueuedSearch = true;
        return;
    }
    m_searchPending = m_backends.size();
    m_searchResults.clear();
    for (GlacierPMBackend* backend : m_backends) {
        backend->searchPackages(name);
    }
}

void DataBase::onSearchPackagesReady(const QVariantList& packages)
{
    if (m_searchPending <= 0) {
        return;
    }
    m_searchResults.append(packages);
    m_searchPending--;
    if (m_searchPending > 0) {
        return;
    }
    if (m_hasQueuedSearch) {
        // The results are for an older query: drop them and search for the newest one
        m_hasQueuedSearch = false;
        searchPackages(m_searchQueued);
        return;
    }
    emit searchPackagesReady(m_searchResults);
}

void DataBase::getUpdates()
{
    if (m_backends.isEmpty()) {
        emit getUpdatesReady(QVariantList());
        return;
    }
    const int gen = ++m_updatesGeneration;
    m_updatesPending = m_backends.size();
    m_updatesResults.clear();
    for (GlacierPMBackend* backend : m_backends) {
        connect(backend, &GlacierPMBackend::getUpdatesReady, this, [this, gen](QVariantList packages) {
            if (gen != m_updatesGeneration) {
                return;
            }
            m_updatesResults.append(packages);
            m_updatesPending--;
            if (m_updatesPending <= 0) {
                emit getUpdatesReady(m_updatesResults);
            } }, Qt::SingleShotConnection);
        backend->getUpdates();
    }
}

void DataBase::getOrphansPackages()
{
    if (m_backends.isEmpty()) {
        emit getOrphansPackagesReady(QVariantList());
        return;
    }
    const int gen = ++m_orphansGeneration;
    m_orphansPending = m_backends.size();
    m_orphansResults.clear();
    for (GlacierPMBackend* backend : m_backends) {
        connect(backend, &GlacierPMBackend::getOrphansPackagesReady, this, [this, gen](QVariantList packages) {
            if (gen != m_orphansGeneration) {
                return;
            }
            m_orphansResults.append(packages);
            m_orphansPending--;
            if (m_orphansPending <= 0) {
                emit getOrphansPackagesReady(m_orphansResults);
            } }, Qt::SingleShotConnection);
        backend->getOrphansPackages();
    }
}

void DataBase::getPackage(const QString& name, const QString& repo)
{
    if (m_backends.isEmpty()) {
        emit getPackageReady(GlacierPackage());
        return;
    }

    const int gen = ++m_packageGeneration;
    m_packageResult = GlacierPackage();
    m_packageFound = false;

    GlacierPMBackend* target = backendForRepo(repo);
    if (target) {
        m_packagePending = 1;
        connect(target, &GlacierPMBackend::getPackageReady, this, [this, gen](GlacierPackage package) {
            if (gen != m_packageGeneration) {
                return;
            }
            if (!package.name.isEmpty()) {
                m_packageResult = package;
                m_packageFound = true;
            }
            m_packagePending--;
            if (m_packagePending <= 0) {
                emit getPackageReady(m_packageResult);
            } }, Qt::SingleShotConnection);
        target->getPackage(name);
        return;
    }

    m_packagePending = m_backends.size();
    for (GlacierPMBackend* backend : m_backends) {
        connect(backend, &GlacierPMBackend::getPackageReady, this, [this, gen](GlacierPackage package) {
            if (gen != m_packageGeneration) {
                return;
            }
            if (!m_packageFound && !package.name.isEmpty()) {
                m_packageResult = package;
                m_packageFound = true;
            }
            m_packagePending--;
            if (m_packagePending <= 0) {
                emit getPackageReady(m_packageResult);
            } }, Qt::SingleShotConnection);
        backend->getPackage(name);
    }
}

QVariantMap DataBase::findPackageByFile(const QString& filePath)
{
    QVariantMap result;
    if (filePath.isEmpty()) {
        return result;
    }

    for (GlacierPMBackend* backend : m_backends) {
        const GlacierPackage pkg = backend->findPackageByFile(filePath);
        if (!pkg.name.isEmpty()) {
            result.insert(QStringLiteral("name"), pkg.name);
            result.insert(QStringLiteral("repo"), pkg.repo);
            result.insert(QStringLiteral("installed"), pkg.installed);
            result.insert(QStringLiteral("version"), pkg.installedVersion.isEmpty() ? pkg.version : pkg.installedVersion);
            return result;
        }
    }

    return result;
}

void DataBase::install(const QString& packageName, const QString& repo)
{
    GlacierPMBackend* backend = backendForRepo(repo);
    if (!backend) {
        qWarning() << "No backend for install" << packageName << repo;
        setDbusInitiated(false);
        return;
    }
    m_transactionActiveCount = 1;
    emit transactionStarted();
    emit emitAction(tr("Installing %1").arg(packageName));
    backend->install(packageName);
}

void DataBase::remove(const QString& packageName, const QString& repo)
{
    GlacierPMBackend* backend = backendForRepo(repo);
    if (!backend) {
        qWarning() << "No backend for remove" << packageName << repo;
        setDbusInitiated(false);
        return;
    }
    m_transactionActiveCount = 1;
    emit transactionStarted();
    emit emitAction(tr("Removing %1").arg(packageName));
    backend->remove(packageName);
}

void DataBase::upgrade(const QString& packageName, const QString& repo)
{
    GlacierPMBackend* backend = backendForRepo(repo);
    if (!backend) {
        if (packageName.isEmpty() && !m_backends.isEmpty()) {
            m_transactionActiveCount = m_backends.size();
            emit transactionStarted();
            emit emitAction(tr("Upgrading all packages"));
            for (GlacierPMBackend* b : m_backends) {
                b->upgrade(QString());
            }
            return;
        }
        qWarning() << "No backend for upgrade" << packageName << repo;
        setDbusInitiated(false);
        return;
    }
    m_transactionActiveCount = 1;
    emit transactionStarted();
    if (packageName.isEmpty()) {
        emit emitAction(tr("Upgrading all packages"));
    } else {
        emit emitAction(tr("Upgrading %1").arg(packageName));
    }
    backend->upgrade(packageName);
}

void DataBase::refresh()
{
    for (GlacierPMBackend* backend : m_backends) {
        backend->update();
    }
    setDbusInitiated(false);
}

void DataBase::listRepositories()
{
    if (m_backends.isEmpty()) {
        emit listRepositoriesReady(QVariantList());
        return;
    }
    const int gen = ++m_reposGeneration;
    m_reposPending = m_backends.size();
    m_reposResults.clear();
    for (GlacierPMBackend* backend : m_backends) {
        connect(backend, &GlacierPMBackend::listRepositoriesReady, this, [this, gen](QVariantList repositories) {
            if (gen != m_reposGeneration) {
                return;
            }
            m_reposResults.append(repositories);
            m_reposPending--;
            if (m_reposPending <= 0) {
                emit listRepositoriesReady(m_reposResults);
            } }, Qt::SingleShotConnection);
        backend->listRepositories();
    }
}

void DataBase::addRepository(const QString& url, const QString& name, const QString& backendId)
{
    GlacierPMBackend* backend = backendForRepo(backendId);
    if (!backend && m_backends.size() == 1) {
        backend = m_backends.first();
    }
    if (!backend) {
        qWarning() << "No backend for addRepository" << url << backendId;
        return;
    }
    backend->addRepository(url, name);
}

void DataBase::removeRepository(const QString& id, const QString& backendId)
{
    GlacierPMBackend* backend = backendForRepo(backendId);
    if (!backend) {
        qWarning() << "No backend for removeRepository" << id << backendId;
        return;
    }
    backend->removeRepository(id);
}

void DataBase::setRepositoryEnabled(const QString& id, bool enabled, const QString& backendId)
{
    GlacierPMBackend* backend = backendForRepo(backendId);
    if (!backend) {
        qWarning() << "No backend for setRepositoryEnabled" << id << backendId;
        return;
    }
    backend->setRepositoryEnabled(id, enabled);
}
