/****************************************************************************
**
** Copyright (C) 2014 Robin Burchell <robin.burchell@viroteck.net>
** Copyright (C) 2016 The Qt Company Ltd.
** Contact: https://www.qt.io/licensing/
**
** Derived from the TUIO touch plugin of the Qt Toolkit (qtuiohandler);
** modified for Companion by the Companion contributors.
**
** $QT_BEGIN_LICENSE:LGPL$
** Commercial License Usage
** Licensees holding valid commercial Qt licenses may use this file in
** accordance with the commercial license agreement provided with the
** Software or, alternatively, in accordance with the terms contained in
** a written agreement between you and The Qt Company. For licensing terms
** and conditions see https://www.qt.io/terms-conditions. For further
** information use the contact form at https://www.qt.io/contact-us.
**
** GNU Lesser General Public License Usage
** Alternatively, this file may be used under the terms of the GNU Lesser
** General Public License version 3 as published by the Free Software
** Foundation and appearing in the file LICENSE.LGPL3 included in the
** packaging of this file. Please review the following information to
** ensure the GNU Lesser General Public License version 3 requirements
** will be met: https://www.gnu.org/licenses/lgpl-3.0.html.
**
** GNU General Public License Usage
** Alternatively, this file may be used under the terms of the GNU
** General Public License version 2.0 or (at your option) the GNU General
** Public license version 3 or any later version approved by the KDE Free
** Qt Foundation. The licenses are as published by the Free Software
** Foundation and appearing in the file LICENSE.GPL2 and LICENSE.GPL3
** included in the packaging of this file. Please review the following
** information to ensure the GNU General Public License requirements will
** be met: https://www.gnu.org/licenses/gpl-2.0.html and
** https://www.gnu.org/licenses/gpl-3.0.html.
**
** $QT_END_LICENSE$
**
****************************************************************************/

#ifndef QQTuioHandler_H
#define QQTuioHandler_H

#include <QObject>
#include <QMap>
#include <QUdpSocket>
#include <QVector>

#include "qtuiocursor_p.h"
#include "qtuiotoken_p.h"
#include "qoscbundle_p.h"
#include "qoscmessage_p.h"
#include "qtuioblob_p.h"
#include "udp_client.h"

class QTuioHandler : public QObject
{
    Q_OBJECT
public:
    explicit QTuioHandler(QObject *parent = nullptr);
    explicit QTuioHandler(const QHostAddress& ip, unsigned port, QObject *parent = nullptr);
    virtual ~QTuioHandler();

signals:
    void cursorEvent(const QMap<int, QTuioCursor>& active_cursors,
                     const QVector<QTuioCursor>& dead_cursors);
    void tokenEvent(QMap<int, QTuioToken> active_token, QVector<QTuioToken> dead_token);
    void blobEvent(QMap<int, QTuioBlob> active_token, QVector<QTuioBlob> dead_token);

public slots:
    void processPackets(const QByteArray&, const QHostAddress&, unsigned);

    void process2DCurSource(const QOscMessage &message);
    void process2DCurAlive(const QOscMessage &message);
    void process2DCurSet(const QOscMessage &message);
    void process2DCurFseq(const QOscMessage &message);

    void process2DObjSource(const QOscMessage &message);
    void process2DObjAlive(const QOscMessage &message);
    void process2DObjSet(const QOscMessage &message);
    void process2DObjFseq(const QOscMessage &message);

    void process2DBlbSource(const QOscMessage &message);
    void process2DBlbAlive(const QOscMessage &message);
    void process2DBlbSet(const QOscMessage &message);
    void process2DBlbFseq(const QOscMessage &message);

protected:

    UdpClient *client_;
    QMap<int, QTuioCursor> active_cursors_;
    QVector<QTuioCursor> dead_cursors_;

    QMap<int, QTuioToken> active_tokens_;
    QVector<QTuioToken> dead_tokens_;

    QMap<int, QTuioBlob> active_bobs_;
    QVector<QTuioBlob> dead_bobs_;
};

#endif // QQTuioHandler_H
