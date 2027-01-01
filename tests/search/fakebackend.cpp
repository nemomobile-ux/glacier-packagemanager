// SPDX-FileCopyrightText: 2026 Nemo Mobile contributors
// SPDX-License-Identifier: LGPL-2.0-or-later

#include "fakebackend.h"

QString FakeBackend::backendId() const
{
    return QStringLiteral("fake");
}

bool FakeBackend::enabled()
{
    return true;
}

void FakeBackend::install(QString packageName)
{
}

void FakeBackend::installFromLocalFile(QString patch)
{
}

void FakeBackend::remove(QString packageName)
{
}

void FakeBackend::upgrade(QString packageName)
{
}

void FakeBackend::update()
{
}

void FakeBackend::searchPackages(const QString& name)
{
    m_searches.append(name);
}

void FakeBackend::answerSearch(const QString& name)
{
    GlacierPackage package;
    package.name = name;
    emit searchPackagesReady(QVariantList { QVariant::fromValue(package) });
}

void FakeBackend::getPackage(const QString& name)
{
    m_packages.append(name);
}

void FakeBackend::answerPackage(const QString& name)
{
    GlacierPackage package;
    package.name = name;
    emit getPackageReady(package);
}
