/**
 * SPDX-FileCopyrightText: 2023 Arjen Hiemstra <ahiemstra@heimr.nl>
 *
 * SPDX-License-Identifier: GPL-2.0-only OR GPL-3.0-only OR LicenseRef-KDE-Accepted-GPL
 */

#include "CommandLineArguments.h"

using namespace Qt::StringLiterals;

CommandLineArguments::CommandLineArguments(QObject *parent)
    : QObject(parent)
{
}

QString CommandLineArguments::pageId() const
{
    return data().pageId;
}

QString CommandLineArguments::pageName() const
{
    return data().pageName;
}

bool CommandLineArguments::preload() const
{
    return data().preload;
}

const CommandLineArguments::Data &CommandLineArguments::data()
{
    if (!s_data.has_value()) {
        static Data s_defaults;
        return s_defaults;
    }
    return *s_data;
}

void CommandLineArguments::initFrom(QCommandLineParser *parser)
{
    s_data = parsedDataFrom(parser);
}

CommandLineArguments::Data CommandLineArguments::parsedDataFrom(QCommandLineParser *parser)
{
    return Data{
        .pageId = parser->value(u"page-id"_s),
        .pageName = parser->value(u"page-name"_s),
        .preload = parser->isSet(u"preload"_s),
    };
}
