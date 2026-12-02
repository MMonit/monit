/*
 * Copyright (C) Tildeslash Ltd. All rights reserved.
 *
 * This program is free software: you can redistribute it and/or modify
 * it under the terms of the GNU Affero General Public License version 3.
 *
 * This program is distributed in the hope that it will be useful,
 * but WITHOUT ANY WARRANTY; without even the implied warranty of
 * MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
 * GNU Affero General Public License for more details.
 *
 * You should have received a copy of the GNU Affero General Public License
 * along with this program.  If not, see <https://www.gnu.org/licenses/>.
 *
 * In addition, as a special exception, the copyright holders give
 * permission to link the code of portions of this program with the
 * OpenSSL library under certain conditions as described in each
 * individual source file, and distribute linked combinations
 * including the two.
 *
 * You must obey the GNU Affero General Public License in all respects
 * for all of the code used other than OpenSSL.
 */


#ifndef STR_INCLUDED
#define STR_INCLUDED
#include <stdarg.h>


/**
 * General purpose <b>String</b> utility <b>class methods</b>.
 *
 * @author https://www.tildeslash.com/
 * @see https://mmonit.com/
 * @file
 */


/**
 * Test if the given string is defined. That is; not NULL nor the empty ("") string
 * @param s The string to test
 * @return true if s is defined, otherwise false
 * @hideinitializer
 */
#define STR_DEF(s) ({ \
    __typeof__((s)[0]) *_str_def = (s); \
    _str_def && *_str_def; \
})


/**
 * Test if the given string is NULL or the empty ("") string
 * @param s The string to test
 * @return true if s is NULL or the empty string, otherwise false
 * @hideinitializer
 */
#define STR_UNDEF(s) (! STR_DEF(s))


/**
 * Removes everything from the first newline (CR|LF)
 * @param s A string to be chomped
 * @return The chomped string
 */
char *Str_chomp(char *s);


/**
 * Remove leading and trailing white space [ \\t\\r\\n]
 * from the string.
 * @param s A string
 * @return s with leading and trailing spaces removed
 */
char *Str_trim(char *s);


/**
 * Remove trailing white space [ \\t\\r\\n] from the string
 * @param s A string
 * @return s with trailing spaces removed
 */
char *Str_rtrim(char *s);


/**
 * Remove white space [ \\t\\r\\n] from both ends of the string, then the
 * pair of quotes, `"` or `'`, that encloses it, then white space from both
 * ends again. One pair is removed and nothing else: a string that does not
 * start and end with the same quote character keeps its quotes, so a caller
 * can see the unbalanced quote. Examples:
 * ```
 * 'abc'        -> abc
 * " abc "      -> abc
 * " 'abc' \t"  -> 'abc'
 * ' "abc"'     -> "abc"
 * "ab' c"      -> ab' c
 * "abc         -> "abc
 * 'abc"        -> 'abc"
 * ```
 * @param s A string
 * @return s with white space and its enclosing pair of quotes removed
 */
char *Str_unquote(char *s);


/**
 * Parses the string argument as a signed decimal integer.
 * @param s A string
 * @return The integer represented by the string argument
 * @exception NumberFormatException If the String does not contain a
 * parsable int
 */
int Str_parseInt(const char *s);


/**
 * Parses the string argument as a signed long long in base 10.
 * @param s A string
 * @return The long long represented by the string argument.
 * @exception NumberFormatException If the String does not contain a
 * parsable long long
 */
long long Str_parseLLong(const char *s);


/**
 * Parses the string argument as a double.
 * @param s A string
 * @return The double represented by the string argument.
 * @exception NumberFormatException If the String does not contain a
 * parsable double
 */
double Str_parseDouble(const char *s);


/**
 * Replaces all occurrences of character `o` with `n` in string `s`.
 * The replacement is done in-place.
 *
 * If `n` is `'\0'`, the string is truncated at the first occurrence
 * of `o`.
 *
 * @param s The string to modify, or NULL
 * @param o The character to replace
 * @param n The replacement character, or `'\0'` to truncate
 * @return s, or NULL if s was NULL
 */
char *Str_replaceChar(char *s, char o, char n);


/**
 * Replaces all occurrences of `a` in the string `*s` with `b`. The search
 * is *case-sensitive*. Matches are found from the start of the string and
 * do not overlap, and what is put in is not searched again, so `b` may
 * contain `a`. Examples:
 * ```
 * char *s = Str_dup("one & two & three");
 * Str_replace(&s, "&", "&amp;") -> "one &amp; two &amp; three"
 * Str_replace(&s, " &amp;", "") -> "one two three"
 * ```
 * If `b` is not longer than `a`, the replacement is done in-place.
 * Otherwise the string is resized once to fit the result and `*s` is set
 * to its new address, which may differ. The string must therefore be heap
 * allocated: it is an unchecked error if it is not, or if `a` or `b` is a
 * part of it.
 *
 * @param s The address of the string to modify
 * @param a The sub-string to replace
 * @param b The string to replace `a` with
 * @return `*s`. If there is nothing to replace it is returned as it is:
 * when `a` is not found, when `*s` or `a` is NULL or the empty string,
 * and when `b` is NULL
 * @exception MemoryException if allocation failed
 * @exception AssertException if s is NULL
 */
char *Str_replace(char **s, char const* const a, char const* const b);


/**
 * Returns true if `a` starts with `b`. The test is *case-insensitive*
 * but depends on all characters in the two strings being translatable
 * in the current locale.
 *
 * `b` is assumed to be the substring of `a`. This means that if `a` is
 * shorter than `b`, this method returns false.
 *
 * If either `a` or `b` is NULL or the empty string, this method returns
 * false. Technically, the empty string is a prefix of every string, but
 * this function is designed to be used as a guard where `b` must represent
 * a meaningful value.
 *
 * @param a The string to search for `b` in
 * @param b The sub-string to test `a` against
 * @return true if a starts with b, otherwise false
 */
bool Str_startsWith(const char *a, const char *b);


/**
 * Returns true if `a` ends with `b`. The test is *case-insensitive*
 * but depends on all characters in the two strings being translatable
 * in the current locale.
 *
 * `b` is assumed to be the substring of `a`. This means that if `a` is
 * shorter than `b`, this method returns false.
 *
 * If either `a` or `b` is NULL or the empty string, this method returns
 * false. Technically, the empty string is a suffix of every string, but
 * this function is designed to be used as a guard where `b` must represent
 * a meaningful value.
 *
 * @param a The string to search for `b` in
 * @param b The sub-string to test `a` against
 * @return true if a ends with b, otherwise false
 */
bool Str_endsWith(const char *a, const char *b);


/**
 * Returns the first substring of <i>a</i> that match the string <code>b</code>.
 * If any of the parameters are NULL or <code>b</code> is an empty string,
 * NULL is returned. The test is <i>case-insensitive</i>.
 * Example:
 * <pre>
 * Str_sub("Haystack with Needle", "needle") -> "Needle"
 * Str_sub("foo bar baz", "bar") -> "bar baz"
 * Str_sub("foo", "foo bar") -> NULL
 * Str_sub("foo", "") -> NULL
 * </pre>
 * @param a The string to search for b in
 * @param b The sub-string to search for in a
 * @return A pointer to the start of the substring in a that contains b,
 * otherwise NULL
 */
char *Str_sub(const char *a, const char *b);


/**
 * Returns true if <i>s</i> contains any characters in the
 * <code>charset</code>. Example:
 * <pre>
 * char *foo = "'bar' (baz)";
 * Str_has("(')", foo) -> true
 * Str_has(",;", foo) -> false
 * Str_has(",;", NULL) -> false
 * </pre>
 * @param charset The characters to test <code>s</code> against
 * @param s The string to test
 * @return true if s contains chars in charset, otherwise false
 */
bool Str_has(const char *charset, const char *s);


/**
 * Returns true if <i>a</i> equals <i>b</i>. The test is
 * <i>case-insensitive</i> but depends on that all characters
 * in the two strings can be translated in the current locale.
 * @param a The string to test for equality with <code>b</code>
 * @param b The string to test for equality with <code>a</code>
 * @return true if a equals b, otherwise false
 */
bool Str_isEqual(const char *a, const char *b);


/**
 * Returns true if <i>a</i> equals <i>b</i>. The
 * test is <i>case-sensitive</i> and compares byte by byte
 * @param a The string to test for equality with <code>b</code>
 * @param b The string to test for equality with <code>a</code>
 * @return true if a equals b, otherwise false
 */
bool Str_isByteEqual(const char *a, const char *b);


/**
 * Returns true if `s` is valid UTF-8 (RFC 3629: no overlong forms,
 * surrogates or code points above U+10FFFF). The empty string is valid UTF-8.
 * NULL is not a string: if `s` is NULL this method returns false.
 * @param s A string
 * @return true if `s` is valid UTF-8, otherwise false
 */
bool Str_isUTF8(const char *s);


/**
 * Copy <code>src</code> into <code>dest</code>, writing at most
 * <code>n</code> bytes <em>including</em> the terminating NUL (i.e. at
 * most <code>n - 1</code> characters are copied). The result is always
 * NUL terminated when <code>n &gt; 0</code>. If <code>src</code> is shorter
 * than <code>n - 1</code>, only <code>strlen(src)</code> characters are
 * copied. If <code>n &lt;= 0</code> and <code>dest</code> is not NULL,
 * <code>dest</code> is set to the empty string.
 * @param dest The destination buffer
 * @param src The string to copy to dest
 * @param n The size of the <code>dest</code> buffer, including the NUL terminator
 * @return A pointer to dest
 */
char *Str_copy(char *dest, const char *src, int n);


/**
 * Returns a copy of <code>s</code>. The caller must free the returned String.
 * @param s A String to duplicate
 * @return A pointer to the duplicated string, NULL if s is NULL
 * @exception MemoryException if allocation failed
 */
char *Str_dup(const char *s);


/**
 * Strdup that duplicates only n char from the given string The caller
 * must free the returned String. If s is shorter than n characters long,
 * all characters of s are copied. I.e. the same as calling Str_dup(s).
 * @param s A string to duplicate
 * @param n The number of bytes to copy from s
 * @return A pointer to the duplicated string, NULL if s is NULL
 * @exception MemoryException if allocation failed
 * @exception AssertException if n is less than 0
 */
char *Str_ndup(const char *s, long n);


/**
 * Creates a new String by merging a formatted string and a variable
 * argument list. The caller must free the returned String.
 * @param s A format string
 * @return The new String or NULL if the string could not be created
 * @exception MemoryException if memory allocation fails
 */
char *Str_cat(const char *s, ...) __attribute__((format (printf, 1, 2)));


/**
 * Creates a new String by merging a formatted string and a variable
 * argument list. The caller must free the returned String.
 * @param s A format string
 * @param ap A variable argument lists
 * @return a new String concatenating s and va_list or NULL on error
 * @exception MemoryException if memory allocation fails
 */
char *Str_vcat(const char *s, va_list ap) __attribute__((format (printf, 1, 0)));


/**
 * Truncate <code>s</code> at <code>n</code> and add a trailing ellipsis
 * to the end of <code>s</code>. If <code>s</code> is shorter than
 * <code>n</code>, <code>s</code> is left untouched otherwise this
 * function modifies <code>s</code>.
 * <pre>
 * Example:
 *  char s[] = "Hello World!";
 *  Str_trunc(s, strlen(s)); -> "Hello World!"
 *  Str_trunc(s, 8); -> "Hello..."
 *  Str_trunc(s, 3); -> "..."
 * </pre>
 * @param s String to truncate at n
 * @param n maximum number of bytes left after truncation
 * @return A pointer to s
 * @exception AssertException if n is less than 0
*/
char *Str_trunc(char *s, int n);


/**
 * Cut string <code>s</code> short at <code>t</code>. That is,
 * remove all bytes in <code>s</code> from and including
 * <code>t</code> to the end of the string. If <code>t</code>
 * is not found in <code>s</code>, <code>s</code> is not modified.
 * <pre>
 * Example:
 *  char s[] = "<text>Hello World</text>";
 *  Str_curtail(s, "</text>"); -> "<text>Hello World"
 *  Str_curtail(s, ">"); -> "<text"
 *  Str_curtail(s, "@"); -> "<text"
 * </pre>
 * @param s String to curtail
 * @param t The sub-string to shorten the string <code>s</code> from
 * @return A pointer to s
 */
char *Str_curtail(char *s, const char *t);


/**
 * Returns true if the string `s` has length greater than or equal to
 * `limit`, that is, if `s` and its `'\0'` do not fit in `limit` bytes.
 * @param s String to test
 * @param limit The limit in bytes to test s against
 * @return true if `s.length >= limit` otherwise false
 * @exception AssertException if limit is less than 0
 */
bool Str_ge(const char *s, int limit);


/**
 * Returns true if the regular expression <code>pattern</code> match
 * the <code>subject</code> string, otherwise false. This function
 * supports POSIX regular expression for <code>pattern</code>. See
 * re_format(7) for details. For example, to test for a valid email
 * address,
 * <pre>
 * Str_match("^[^@ ]+@([-a-zA-Z0-9]+\\.)+[a-zA-Z]{2,}$", "foo@bar.baz") -> true
 * </pre>
 * @param pattern the regular expression
 * @param subject the string to match against pattern
 * @return true if subject match pattern, otherwise false
 * @exception AssertException if pattern is invalid or cannot be
 * compiled.
 */
bool Str_match(const char *pattern, const char *subject);


/**
 * Compare case sensitive two strings. Facade function for strcmp(3)
 * that can be used as the comparison function in a Table or a Set
 * @param x A String
 * @param y A String
 * @return 0 if x and y are equal otherwise a non-zero integer
 * @see Table.h and Set.h
 */
int Str_cmp(const void *x, const void *y);


/**
 * Compare two strings in constant time. This function is designed to
 * mitigate side-channel attacks, such as those that might occur when
 * comparing sensitive data like credentials.
 *
 * Note: For best security, use this function to compare strings of
 * identical length, such as fixed size hashes. Otherwise a timing
 * differences may be introduced based on string length.
 *
 * @param a A string to compare for equality with 'b'
 * @param b A string to compare for equality with 'a'
 * @return true if 'a' and 'b' are equal in both content and length;
 * otherwise, false
 */
bool Str_authcmp(const char *a, const char *b);


#endif

