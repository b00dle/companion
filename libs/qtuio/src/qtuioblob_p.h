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

#ifndef TUIO_BLOB_H
#define TUIO_BLOB_H

#include <cmath>
#include <Qt>

class QTuioBlob
{
    public:

        QTuioBlob(int id = -1)
            : id_(id)
            , x_()
            , y_()
            , angle_()
            , width_()
            , height_()
            , area_()
            , vx_()
            , vy_()
            , vr_()
            , acceleration_()
            , rotation_accel_()
        {}

        int id() const {return id_;}

        void setX(float x ) {
            if (state() == Qt::TouchPointStationary &&
                    !qFuzzyCompare(x_ + 2.0, x + 2.0)) { // +2 because 1 is a valid value, and qFuzzyCompare can't cope with 0.0
                setState(Qt::TouchPointMoved);
            }
            x_ = x;
        }
        float x() const {return x_;}

        void setY(float y) {

            if (state() == Qt::TouchPointStationary &&
                    !qFuzzyCompare(y_ + 2.0, y + 2.0)) { // +2 because 1 is a valid value, and qFuzzyCompare can't cope with 0.0
                setState(Qt::TouchPointMoved);
            }
            y_ = y;
        }
        float y() const { return y_;}


        void setVX(float vx) { vx_ = vx; }
        float vx() const { return vx_; }

        void setVY(float vy) { vy_ = vy; }
        float vy() const { return vy_; }

        void setAcceleration(float acceleration) { acceleration_ = acceleration; }
        float acceleration() const { return acceleration_; }

        void setAngle(float angle)
        {
            if (angle > M_PI)
                angle = angle - M_PI * 2.0; // zero is pointing upwards, and is the default; but we want to have negative angles when rotating left
            if (state() == Qt::TouchPointStationary &&
                    !qFuzzyCompare(angle_ + 2.0, angle + 2.0)) { // +2 because 1 is a valid value, and qFuzzyCompare can't cope with 0.0
                setState(Qt::TouchPointMoved);
            }
            angle_ = angle;
        }
        float angle() const { return angle_; }

        void setState(const Qt::TouchPointState &state) { state_ = state; }
        Qt::TouchPointState state() const { return state_; }

        void setWidth(float w) { width_ = w;}
        float width() const { return width_;}

        void setHeight(float h) { height_ = h;}
        float height() const { return height_;}

        void setArea(float a) { area_ = a;}
        float area() const { return area_;}

        void setVR(float rs) { vr_ = rs;}
        float vr() const { return vr_;}

        void setRotationAcceleration(float ra) { rotation_accel_ = ra;}
        float rotationAcceleration() const { return rotation_accel_;}

    private:
        int id_;
        float x_;
        float y_;
        float angle_;
        float width_;
        float height_;
        float area_;
        float vx_;
        float vy_;
        float vr_;
        float acceleration_;
        float rotation_accel_;
        Qt::TouchPointState state_;

};

#endif // TUIO_BLOB_H
