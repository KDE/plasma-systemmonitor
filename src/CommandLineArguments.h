/**
 * SPDX-FileCopyrightText: 2023 Arjen Hiemstra <ahiemstra@heimr.nl>
 *
 * SPDX-License-Identifier: GPL-2.0-only OR GPL-3.0-only OR LicenseRef-KDE-Accepted-GPL
 */

#pragma once

#include <QCommandLineParser>
#include <QObject>
#include <QPointer>
#include <qqmlregistration.h>

#include <KAboutData>

#include <optional>

class CommandLineArguments : public QObject
{
    Q_OBJECT
    Q_PROPERTY(QString pageId READ pageId CONSTANT)
    Q_PROPERTY(QString pageName READ pageName CONSTANT)
    Q_PROPERTY(bool preload READ preload CONSTANT)
    QML_ELEMENT
    QML_SINGLETON

public:
    struct Data {
        QString pageId;
        QString pageName;
        bool preload;
    };

    explicit CommandLineArguments(QObject *parent = nullptr);

    QString pageId() const;
    QString pageName() const;
    bool preload() const;

    static const Data &data();
    static void initFrom(QCommandLineParser *parser);

    static Data parsedDataFrom(QCommandLineParser *parser);

private:
    inline static std::optional<Data> s_data;
};
