/**
 * @file
 * The <C>Integer</C> specification and body provides a value object
 * type for ints.
 *
 * @author Dr. Thomas Tensi
 * @date   2020-08
 */

/*====================*/

#pragma once

/*=========*/
/* IMPORTS */
/*=========*/

#include <cmath>
#include <stdexcept>
#include "Character.h"

/*====================*/

namespace BaseTypes::Primitives {

    /**
     * An <C>Integer</C> object wraps a value of the associated
     * primitive type in an object.  An object of type Integer
     * contains a single internal variable whose type is some kind of
     * integer (int, long, ...).
     *
     * An important benefit of this approach is that all free-floating
     * functions on integers are gathered into a single class.
     */
    struct Integer : GenericNumber<Integer, int> {

        /*--------------------*/
        /* constructors       */
        /*--------------------*/

        /**
         * Initializes integer to an unspecified value.
         */
        Integer ()
        {
        }

        /*--------------------*/

        /**
         * Initializes integer from primitive int <C>i</C>.
         *
         * @param[in] i  int value
         */
        Integer (IN int i)
        {
            _value = i;
        }

        /*--------------------*/

        /**
         * Initializes integer from natural <C>n</C>.
         *
         * @param[in] n  natural value
         */
        Integer (IN Natural n)
        {
            _value = int(size_t(n));
        }

        /*--------------------*/
        /* type conversions   */
        /*--------------------*/

        /**
         * Returns string representation of integer with precision and
         * padding information.
         *
         * @param[in] precision  minimum number of valid digits
         * @param[in] padString  string to use for left padding
         * @return  string representation
         */
        String toString (IN Natural precision = Natural{0},
                         IN String& padString = "0") const
        {
            const Boolean isNegative = (_value < 0);
            String result;
            String decimalDigitList = "0123456789";
            Natural n = std::abs(_value);

            do {
                Natural digitValue = n % 10;
                n = n / 10;
                Character digit = decimalDigitList.at((size_t) digitValue);
                result = digit.toString() + result;
            } while (n > 0);

            const Natural length{result.size() + (isNegative ? 1 : 0)};
            Natural padCount =
                (precision > length ? precision - length : 0);

            while (padCount > 0) {
                result = padString + result;
                padCount--;
            }

            result = (isNegative ? "-" : "") + result;
            return result;
        }

        /*--------------------*/

        /**
         * Returns the current value as a floating point value upon
         * explicit conversion.
         *
         * @return current value as a floating point value
         */
        explicit operator float () const
        {
            return float(_value);
        }

        /*--------------------*/

        /**
         * Returns the current value as a floating point value upon
         * explicit conversion.
         *
         * @return current value as a floating point value
         */
        explicit operator double () const
        {
            return double(_value);
        }

        /*--------------------*/

        /**
         * Returns the current value as a size_t value upon
         * explicit conversion.
         *
         * @return current value as a size_t value
         */
        explicit operator size_t () const
        {
            return size_t(_value);
        }

        /*--------------------*/

        /**
         * Returns the current value as a natural value upon
         * explicit conversion.
         *
         * @return current value as a natural value
         */
        explicit operator Natural () const
        {
            return Natural{int(_value)};
        }

        /*--------------------*/

        /**
         * Returns string representation of integer <C>i</C> with
         * default precision and padding information.
         *
         * @param[in] i  integer value to be converted to a string
         * @return  string representation
         */
        static String toString (IN Integer& i)
        {
            return i.toString();
        }

        /*--------------------*/

        /**
         * Returns natural representation of integer <C>i</C>; fails
         * when integer is negative.
         *
         * @param[in] i  integer value to be converted to a natural
         * @return  natural representation
         */
        static Natural toNatural (IN Integer& i)
        {
            if (i < 0) {
                throw std::range_error("negative value not "
                                       "allowed for natural");
            }

            return Natural{size_t(i)};
        }

        /*--------------------*/
        /* operators          */
        /*--------------------*/

        /**
         * Returns the modulus of current value and <C>other</C>.
         *
         * @param[in] other  other integer value to be used as
         *                   divisor
         * @return  modulus of current and <C>other</C>.
         */
        Integer operator % (IN Integer other) const
        {
            return Integer{_value % other._value};
        }

        /*--------------------*/

        /**
         * Postincrements current value.
         *
         * @return  previous value of integer
         */
        Integer operator ++ (int)
        {
            return Integer{_value++};
        }

        /*--------------------*/

        /**
         * Preincrements current value.
         *
         * @return  current value of integer
         */
        Integer operator ++ ()
        {
            return Integer{++_value};
        }

        /*--------------------*/

        /**
         * Postdecrements current value.
         *
         * @return  previous value of integer
         */
        Integer operator -- (int)
        {
            return Integer{_value--};
        }

        /*--------------------*/

        /**
         * Predecrements current value.
         *
         * @return  current value of integer
         */
        Integer operator -- ()
        {
            return Integer{--_value};
        }

        /*-----------------------------*/
        /* advanced functions (static) */
        /*-----------------------------*/

        /**
         * Returns the absolute value of <C>x</C> as integer value.
         *
         * @param[in] i  some integer value
         * @return  the absolute value of <C>i</C>
         */
        static Integer abs (IN Integer i)
        {
            return Integer{std::abs(int(i))};
        }

        /*--------------------*/

        /**
         * Returns the ceiling of <C>x</C> as integer value.
         *
         * @param[in] x  some real value
         * @return  the least integer value that is greater or equal to
         *          <C>x</C>
         */
        static Integer ceiling (IN double x)
        {
            return Integer{int(std::ceil(x))};
        }

        /*--------------------*/

        /**
         * Returns the floor of <C>x</C> as integer value.
         *
         * @param[in] x  some real value
         * @return  the largest integer value that is smaller or equal to
         *          <C>x</C>
         */
        static Integer floor (IN double x)
        {
            return Integer{int(std::floor(x))};
        }

        /*--------------------*/

        /**
          * Returns the integer modulus of <C>i</C> and <C>other</C>;
          * brings result into the range [0,<C>other</C>)
          *
          * @param[in] i      some integer value
          * @param[in] other  the dividend value
          * @return remainder of division in range [0,<C>other</C>)
          */
        static Integer mod (IN Integer i, IN Integer other)
        {
            int iv = i._value;
            int ov = other._value;
            return Integer{i >= Integer{0} ? iv % ov : (ov - iv) % ov};
        }

        /*--------------------*/

        /**
         * Returns <C>base</C> to the <C>exponent</C> power.
         *
         * @param[in] base      some integer value
         * @param[in] exponent  some integer value
         * @return  base^exponent
         */
        static Integer power (IN Integer base,
                              IN Integer exponent)
        {
            return Integer{int(pow(base._value, exponent._value))};
        }

        /*--------------------*/

        /**
         * Rounds <C>x</C> to the nearest integer value.
         *
         * @param[in] x  some double value
         * @return  the integer value with least distance to <C>x</C>
         */
        static Integer round (IN double x)
        {
            return (x >= 0 ? floor(x + 0.5) : ceiling(x - 0.5));
        }

        /*--------------------*/
        /* advanced methods   */
        /*--------------------*/

        /**
         * Returns the absolute value of current value as integer
         * value.
         *
         * @return  the absolute value of current value
         */
        Integer abs ()
        {
            return Integer::abs(*this);
        }

        /*--------------------*/

        /**
          * Returns the integer modulus of current value and
          * <C>other</C>; brings result into the range
          * [0,<C>other</C>)
          *
          * @param[in] other  the dividend value
          * @return remainder of division in range [0,<C>other</C>)
          */
        Integer mod (IN Integer other)
        {
            return mod(*this, other);
        }

        /*--------------------*/

        /**
         * Returns current value to the <C>exponent</C> power.
         *
         * @param[in] exponent  some integer value
         * @return  current^exponent
         */
        Integer power (IN Integer exponent)
        {
            return power(*this, exponent);
        }

    };

}
