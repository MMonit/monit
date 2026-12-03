#include "Config.h"

#include <stdio.h>
#include <stdlib.h>
#include <assert.h>
#include <string.h>
#include <stdarg.h>

#include "Bootstrap.h"
#include "Str.h"


/**
 * Str.c unity tests
 */


// A plain left to right replace of each a in s with b, written to out
static void _replaced(char *out, const char *s, const char *a, const char *b) {
        size_t alen = strlen(a), blen = strlen(b);
        while (*s) {
                if (strncmp(s, a, alen) == 0) {
                        memcpy(out, b, blen);
                        out += blen;
                        s += alen;
                } else {
                        *out++ = *s++;
                }
        }
        *out = 0;
}


// The i-th string over "ab", shortest first: "", "a", "b", "aa", "ba", ...
static char *_word(char *word, int i) {
        int n = 0;
        for (; i >= (1 << n); n++)
                i -= 1 << n;
        for (int j = 0; j < n; j++)
                word[j] = "ab"[(i >> j) & 1];
        word[n] = 0;
        return word;
}


int main(void) {

        Bootstrap(); // Need to initialize library

        printf("============> Start Str Tests\n\n");

        printf("=> Test1: copy\n");
        {
                char s3[STRLEN];
                printf("\tResult: %s\n", Str_copy(s3, "The abc house", 8));
                assert(Str_isEqual(s3, "The abc")); // n=8 => 7 chars + '\0'
                printf("\tTesting for NULL argument\n");
                assert(!Str_copy(NULL, NULL, 7));
                assert(Str_isEqual(Str_copy(s3, NULL, sizeof(s3)), ""));
                char s3b[4];
                Str_copy(s3b, "abcdef", 4);         // truncates to n-1 = 3 chars
                assert(Str_isEqual(s3b, "abc"));
                Str_copy(s3b, "ab", 4);             // src shorter than n-1: full copy
                assert(Str_isEqual(s3b, "ab"));
                Str_copy(s3b, "xyz", 1);            // n=1: room for '\0' only
                assert(Str_isEqual(s3b, ""));
        }
        printf("=> Test1: OK\n\n");

        printf("=> Test2: dup\n");
        {
                char *s4 = Str_dup("abc123");
                printf("\tResult: %s\n", s4);
                assert(Str_isEqual(s4, "abc123"));
                printf("\tTesting for NULL argument\n");
                assert(!Str_dup(NULL));
                FREE(s4);
        }
        printf("=> Test2: OK\n\n");

        printf("=> Test3: ndup\n");
        {
                char *s5 = Str_ndup("abc123", 3);
                printf("\tResult: %s\n", s5);
                assert(Str_isEqual(s5, "abc"));
                printf("\tTesting for NULL argument\n");
                assert(!Str_ndup(NULL, 3));
                FREE(s5);
        }
        printf("=> Test3: OK\n\n");

        printf("=> Test4: Str_cat & Str_vcat\n");
        {
                char *s6;
                s6 = Str_cat("%s://%s%s?%s", "https", "foo.bar",
                                   "/uri", "abc=123");
                printf("\tResult: %s\n", s6);
                assert(Str_isEqual(s6, "https://foo.bar/uri?abc=123"));
                FREE(s6);
                printf("\tTesting for NULL arguments\n");
                s6 = Str_cat(NULL);
                assert(s6==NULL);
                FREE(s6);
        }
        printf("=> Test4: OK\n\n");

        printf("=> Test5: chomp\n");
        {
                char s3[] = "abc\r\n123";
                printf("\tResult: %s\n", Str_chomp(s3));
                assert(Str_isEqual(s3, "abc"));
                printf("\tTesting for NULL argument\n");
                assert(!Str_chomp(NULL));
        }
        printf("=> Test5: OK\n\n");

        printf("=> Test6: trim\n");
        {
                char er[]  = "   ";
                char elr[] = "   ";
                char or[]  = " a ";
                char olr[] = " a ";
                char s4[]  = "  \t abc \r\n\t ";
                printf("\tResult: %s\n", Str_trim(s4));
                assert(Str_isEqual(s4, "abc"));
                printf("\tTesting for NULL argument\n");
                assert(!Str_trim(NULL));
                assert(Str_isEqual(Str_rtrim(er), ""));
                assert(Str_isEqual(Str_trim(elr), ""));
                assert(Str_isEqual(Str_rtrim(or), " a"));
                assert(Str_isEqual(Str_trim(olr), "a"));
                assert(Str_isEqual(Str_trim(olr), "a"));
        }
        printf("=> Test6: OK\n\n");

        printf("=> Test7: unquote\n");
        {
                static const struct { const char *s, *unquoted; } strings[] = {
                        // The pair around the string goes, with the white space on both sides of each quote
                        {"\"abc\"", "abc"},
                        {"'abc'", "abc"},
                        {"'a'", "a"},
                        {" \t\"abc\"\r\n", "abc"},
                        {"\" abc def \t\"", "abc def"},
                        {"\"\"", ""},
                        {"''", ""},
                        {"' \t '", ""},
                        // One pair only: a quote inside it is text
                        {"\"ab' c \"", "ab' c"},
                        {"\" 'abc' \t\"", "'abc'"},
                        {"' \"abc\"'", "\"abc\""},
                        {"\"\"abc\"\"", "\"abc\""},
                        {"''abc''", "'abc'"},
                        {"\"name='x'\"", "name='x'"},
                        {"'W/\"v1\"'", "W/\"v1\""},
                        {"\"it's\"", "it's"},
                        {"\"a\" \"b\"", "a\" \"b"},
                        // No pair around the string: white space goes, quotes stay
                        {"abc", "abc"},
                        {" \t abc def \r\n", "abc def"},
                        {"W/\"v1\"", "W/\"v1\""},
                        {"a=\"b\"", "a=\"b\""},
                        {"\"a\"b", "\"a\"b"},
                        {"it's", "it's"},
                        // A quote with no partner stays
                        {"\"abc", "\"abc"},
                        {"abc'", "abc'"},
                        {"'abc\"", "'abc\""},
                        {"\"'abc", "\"'abc"},
                        {"abc'\"", "abc'\""},
                        {" \"abc\t", "\"abc"},
                        {"\" abc", "\" abc"},
                        {"\"", "\""},
                        {" ' ", "'"},
                        {"'\"", "'\""},
                        // Nothing to unquote
                        {"", ""},
                        {" \t\r\n ", ""},
                };
                for (size_t i = 0; i < sizeof(strings) / sizeof(strings[0]); i++) {
                        char s[STRLEN];
                        Str_copy(s, strings[i].s, sizeof(s));
                        assert(Str_unquote(s) == s);
                        printf("\t%2zu: [%s]\n", i, s);
                        assert(Str_isByteEqual(s, strings[i].unquoted));
                }
                assert(! Str_unquote(NULL));
        }
        printf("=> Test7: OK\n\n");
        
        printf("=> Test8: parseInt, parseLLong, parseDouble\n");
        {
                char i[STRLEN] = "   -2812 bla";
                char ll[STRLEN] = "  2147483642 blabla";
                char d[STRLEN] = "  2.718281828 this is e";
                char de[STRLEN] = "1.495E+08 kilometer = An Astronomical Unit";
                char ie[STRLEN] = " 9999999999999999999999999999999999999999";
                char ie2[] = " 9999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999999";
                printf("\tResult:\n");
                printf("\tParsed int = %d\n", Str_parseInt(i));
                assert(Str_parseInt(i)==-2812);
                TRY
                {
                        assert(Str_parseInt(NULL) == 0);
                        assert(false);
                }
                CATCH(NumberFormatException)
                {
                        printf("\tok\n");
                }
                END_TRY;
                TRY
                {
                        assert(Str_parseInt("") == 0);
                        assert(false);
                }
                CATCH(NumberFormatException)
                {
                        printf("\tok\n");
                }
                END_TRY;
                TRY
                {
                        Str_parseInt(ie);
                        assert(false);
                }
                CATCH(NumberFormatException)
                {
                        printf("\tok\n");
                }
                END_TRY;
                printf("\tParsed long long = %lld\n", Str_parseLLong(ll));
                assert(Str_parseLLong(ll)==2147483642);
                TRY
                {
                        assert(Str_parseLLong(NULL) == 0);
                        assert(false);
                }
                CATCH(NumberFormatException)
                {
                        printf("\tok\n");
                }
                END_TRY;
                TRY
                {
                        assert(Str_parseLLong("") == 0);
                        assert(false);
                }
                CATCH(NumberFormatException)
                {
                        printf("\tok\n");
                }
                END_TRY;
                TRY
                {
                        Str_parseLLong(ie2);
                        assert(false);
                }
                CATCH(NumberFormatException)
                {
                        printf("\tok\n");
                }
                END_TRY;
                printf("\tParsed double = %.9f\n", Str_parseDouble(d));
                assert(Str_parseDouble(d)==2.718281828);
                printf("\tParsed double exp = %.3e\n", Str_parseDouble(de));
                assert(Str_parseDouble(de)==1.495e+08);
                TRY
                {
                        assert(Str_parseDouble(NULL) == 0);
                        assert(false);
                }
                CATCH(NumberFormatException)
                {
                        printf("\tok\n");
                }
                END_TRY;
                TRY
                {
                        assert(Str_parseDouble("") == 0);
                        assert(false);
                }
                CATCH(NumberFormatException)
                {
                        printf("\tok\n");
                }
                END_TRY;
                TRY
                {
                        printf("%lf\n", Str_parseDouble(ie2));
                        assert(false);
                }
                CATCH(NumberFormatException)
                {
                        printf("\tok\n");
                }
                END_TRY;
        }
        printf("=> Test8: OK\n\n");

        printf("=> Test9: replace\n");
        {
                char s9[] = "abccba";
                printf("\tResult: %s\n", Str_replaceChar(s9, 'b', 'X'));
                assert(Str_isEqual(s9, "aXccXa"));
                printf("\tTesting for NULL argument\n");
                assert(!Str_replaceChar(NULL, 'b', 'X'));
        }
        printf("=> Test9: OK\n\n");

        printf("=> Test10: startsWith\n");
        {
                char *a = "mysql://localhost:3306/zild?user=root&password=swordfish";
                printf("\tResult: starts with mysql - %s\n", Str_startsWith(a, "mysql") ? "yes" : "no");
                assert(Str_startsWith(a, "mysql"));
                assert(!Str_startsWith(a, "sqlite"));
                assert(Str_startsWith("sqlite", "sqlite"));
                printf("\tTesting for NULL and NUL argument\n");
                assert(!Str_startsWith(a, NULL));
                assert(!Str_startsWith(a, ""));
                assert(!Str_startsWith(NULL, "mysql"));
                assert(!Str_startsWith("", NULL));
                assert(!Str_startsWith(NULL, NULL));
                assert(!Str_startsWith("", ""));
                assert(!Str_startsWith("/", "/WEB-INF"));
        }
        printf("=> Test10: OK\n\n");

        printf("=> Test11: endsWith\n");
        {
                char *a = "mysql://localhost:3306";
                printf("\tResult: ends with 3306 - %s\n", Str_endsWith(a, "3306") ? "yes" : "no");
                assert(Str_endsWith(a, "3306"));
                assert(!Str_endsWith(a, "sqlite"));
                assert(Str_endsWith("sqlite", "sqlite"));
                printf("\tTesting for NULL and NUL argument\n");
                assert(!Str_endsWith(a, NULL));
                assert(!Str_endsWith(a, "")); // a ends with 0
                assert(!Str_endsWith(NULL, "mysql"));
                assert(!Str_endsWith("", NULL));
                assert(!Str_endsWith(NULL, NULL));
                assert(!Str_endsWith("", ""));
                assert(!Str_endsWith("abc", "defabc"));
        }
        printf("=> Test11: OK\n\n");

        printf("=> Test12: isEqual\n");
        {
                char *a = "mysql://localhost:3306";
                printf("\tResult: is equal - %s\n", Str_isEqual(a, "mysql://localhost:3306") ? "yes" : "no");
                assert(Str_isEqual("sqlite", "sqlite"));
                printf("\tTesting for NULL and NUL argument\n");
                assert(!Str_isEqual(a, NULL));
                assert(!Str_isEqual(a, ""));
                assert(!Str_isEqual(NULL, "mysql"));
                assert(!Str_isEqual("", NULL));
                assert(!Str_isEqual(NULL, NULL));
                assert(Str_isEqual("", ""));
        }
        printf("=> Test12: OK\n\n");

        printf("=> Test13: trail\n");
        {
                char s[] = "This string will be trailed someplace";
                assert(Str_trunc(NULL, 100) == NULL);
                assert(Str_isEqual(Str_trunc("", 0), ""));
                assert(Str_isEqual(Str_trunc(s, (int)strlen(s)), "This string will be trailed someplace"));
                printf("\tResult: %s\n", Str_trunc(s, 30));
                assert(Str_isEqual(s, "This string will be trailed..."));
                printf("\tResult: %s\n", Str_trunc(s, 3));
                assert(Str_isEqual(s, "..."));
                printf("\tResult: %s\n", Str_trunc(s, 0));
                assert(Str_isEqual(s, ""));
        }
        printf("=> Test13: OK\n\n");

        printf("=> Test14: regular expression match\n");
        {
                char *phone_pattern = "^[-0-9+( )]{7,40}$";
                char *email_pattern = "^[^@ ]+@([-a-zA-Z0-9]+\\.)+[a-zA-Z]{2,}$";
                char *valid_phone1 = "+4797141255";
                char *valid_phone2 = "(47)-97-14-12-55";
                char *invalid_phone1 = "141255";
                char *invalid_phone2 = "(47)971412551234567890123456789012345678901234567890";
                char *invalid_phone3 = "";
                char *invalid_phone4 = "abc123";
                char *valid_email1 = "hauk@TILDESLASH.com";
                char *valid_email2 = "jan-henrik.haukeland@haukeland.co.uk";
                char *invalid_email1 = "hauktildeslash.com";
                char *invalid_email2 = "";
                char *invalid_email3 = "hauk@tildeslashcom";
                char *invalid_email4 = "hauk@æøåtildeslash.com";
                char *invalid_pattern = "^[[";
                // phone
                printf("\tResult: match(%s, %s)\n", phone_pattern, valid_phone1);
                assert(Str_match(phone_pattern, valid_phone1));
                printf("\tResult: match(%s, %s)\n", phone_pattern, valid_phone2);
                assert(Str_match(phone_pattern, valid_phone2));
                printf("\tResult: match(%s, %s)\n", phone_pattern, invalid_phone1);
                assert(! Str_match(phone_pattern, invalid_phone1));
                printf("\tResult: match(%s, %s)\n", phone_pattern, invalid_phone2);
                assert(! Str_match(phone_pattern, invalid_phone2));
                printf("\tResult: match(%s, %s)\n", phone_pattern, invalid_phone3);
                assert(! Str_match(phone_pattern, invalid_phone3));
                printf("\tResult: match(%s, %s)\n", phone_pattern, invalid_phone4);
                assert(! Str_match(phone_pattern, invalid_phone4));
                // email
                printf("\tResult: match(%s, %s)\n", email_pattern, valid_email1);
                assert(Str_match(email_pattern, valid_email1));
                printf("\tResult: match(%s, %s)\n", email_pattern, valid_email2);
                assert(Str_match(email_pattern, valid_email2));
                printf("\tResult: match(%s, %s)\n", email_pattern, invalid_email1);
                assert(! Str_match(email_pattern, invalid_email1));
                printf("\tResult: match(%s, %s)\n", email_pattern, invalid_email2);
                assert(! Str_match(email_pattern, invalid_email2));
                printf("\tResult: match(%s, %s)\n", email_pattern, invalid_email3);
                assert(! Str_match(email_pattern, invalid_email3));
                printf("\tResult: match(%s, %s)\n", email_pattern, invalid_email4);
                assert(! Str_match(email_pattern, invalid_email4));
                // invalid regex
                TRY
                {
                        Str_match(invalid_pattern, valid_email1);
                        fprintf(stderr, "Invalid regex test failed\n");
                        exit(1);
                }
                CATCH(AssertException)
                {
                        printf("\tok\n");
                }
                END_TRY;
        }
        printf("=> Test14: OK\n\n");

        printf("=> Test15: substring\n");
        {
                assert(Str_sub("foo bar baz", "bar"));
                assert(!  Str_sub("foo bar baz", "barx"));
                assert(Str_isEqual(Str_sub("foo bar baz", "baz"), "baz"));
                assert(Str_sub("foo bar baz", "foo bar baz"));
                assert(Str_sub("a", "a"));
                assert(! Str_sub("a", "b"));
                assert(! Str_sub("", ""));
                assert(! Str_sub("foo", ""));
                assert(! Str_sub("abc", "abcdef"));
                assert(! Str_sub("foo", "foo bar"));
                assert(Str_isEqual(Str_sub("foo foo bar", "foo bar"), "foo bar"));
                assert(Str_sub("foo foo bar foo bar baz fuu", "foo bar baz"));
                assert(Str_isEqual(Str_sub("abcd abcc", "abcc"), "abcc"));
        }
        printf("=> Test15: OK\n\n");

        printf("=> Test16: Str_has\n");
        {
                char *foo = "'bar' (baz)";
                assert(Str_has("(')", foo));
                assert(! Str_has(",;", foo));
        }
        printf("=> Test16: OK\n\n");

        printf("=> Test17: Str_curtail\n");
        {
                char s[] = "<text>Hello World</text>";
                assert(Str_isByteEqual(Str_curtail(s, "</text>"), "<text>Hello World"));
                assert(Str_isByteEqual(Str_curtail(s, ">"), "<text"));
                assert(Str_isByteEqual(Str_curtail(s, "@"), "<text"));
                assert(Str_isByteEqual(NULL, "a") == false);
                assert(Str_isByteEqual("a", NULL) == false);
                assert(Str_isByteEqual(NULL, NULL) == false);
        }
        printf("=> Test17: OK\n\n");

        printf("=> Test18: Str_authcmp\n");
        {
                assert(!Str_authcmp(NULL,     NULL));
                assert(!Str_authcmp("abcdef", NULL));
                assert(!Str_authcmp(NULL,     "abcdef"));
                assert(!Str_authcmp("",     "abcdef"));
                assert(!Str_authcmp("abcdef",     ""));
                assert(Str_authcmp("abcdef", "abcdef"));
                assert(!Str_authcmp("abcdef", "ABCDEF"));
                char *a = "da091173a92116fc7b86990368647f99228cd0b5d993e93248b501e059674b7e";
                char *b = "9b594557f02a0084bcd10cbb160406618312ce6612aeb8da86e57b2929fa1465";
                assert(!Str_authcmp(a, b));
                assert(Str_authcmp(a, a));
                // Different length strings
                assert(!Str_authcmp("abc", "abcdef"));
                assert(!Str_authcmp("abcdef", "abc"));
                assert(!Str_authcmp("a", "ab"));
                assert(!Str_authcmp("ab", "a"));
        }
        printf("=> Test18: OK\n\n");

        printf("=> Test19: Str_cmp\n");
        {
                assert(Str_cmp("foo", "foo") == 0);
                assert(Str_cmp("foo", "FOO") != 0);
                assert(Str_cmp("foo", "bar") != 0);
        }
        printf("=> Test19: OK\n\n");

        printf("=> Test20: Str_ge\n");
        {
                assert(!Str_ge("ab", 3)); // "ab" and its '\0' fit in 3 bytes
                assert(Str_ge("ab", 2));
                assert(Str_ge("ab", 0));
                assert(Str_ge("", 0));
                assert(!Str_ge("", 1));
                assert(!Str_ge(NULL, 10));
                // A limit that is a buffer size: 255 characters fit in STRLEN bytes, 256 do not
                char name[STRLEN + 1] = {0};
                memset(name, 'a', STRLEN);
                assert(Str_ge(name, STRLEN));
                name[STRLEN - 1] = 0;
                assert(!Str_ge(name, STRLEN));
        }
        printf("=> Test20: OK\n\n");

        printf("=> Test21: Str_isUTF8\n");
        {
                assert(Str_isUTF8(""));
                assert(Str_isUTF8("Hello World!"));
                assert(Str_isUTF8("Tromsø, 東京, 😀"));
                // The first and last code point of each length, and around the surrogates
                assert(Str_isUTF8("\x7F"));
                assert(Str_isUTF8("\xC2\x80"));
                assert(Str_isUTF8("\xDF\xBF"));
                assert(Str_isUTF8("\xE0\xA0\x80"));
                assert(Str_isUTF8("\xED\x9F\xBF"));
                assert(Str_isUTF8("\xEE\x80\x80"));
                assert(Str_isUTF8("\xEF\xBF\xBF"));
                assert(Str_isUTF8("\xF0\x90\x80\x80"));
                assert(Str_isUTF8("\xF4\x8F\xBF\xBF"));
                // Overlong forms
                assert(! Str_isUTF8("\xC0\x80"));
                assert(! Str_isUTF8("\xC1\xBF"));
                assert(! Str_isUTF8("\xE0\x80\x80"));
                assert(! Str_isUTF8("\xE0\x9F\xBF"));
                assert(! Str_isUTF8("\xF0\x80\x80\x80"));
                assert(! Str_isUTF8("\xF0\x8F\xBF\xBF"));
                // Surrogates, and above U+10FFFF
                assert(! Str_isUTF8("\xED\xA0\x80"));
                assert(! Str_isUTF8("\xED\xBF\xBF"));
                assert(! Str_isUTF8("\xF4\x90\x80\x80"));
                assert(! Str_isUTF8("\xF5\x80\x80\x80"));
                assert(! Str_isUTF8("\xFF"));
                // A lone continuation byte, a bad one, and characters cut short by the end
                assert(! Str_isUTF8("a\x80"));
                assert(! Str_isUTF8("\xE2\x28\xA1"));
                assert(! Str_isUTF8("a\xC3"));
                assert(! Str_isUTF8("a\xE2\x82"));
                assert(! Str_isUTF8("a\xF0\x9F\x98"));
                // NULL is not a string
                assert(! Str_isUTF8(NULL));
        }
        printf("=> Test21: OK\n\n");

        printf("=> Test22: Str_replace\n");
        {
                static const struct { const char *s, *a, *b, *replaced; } strings[] = {
                        // Not longer
                        {"one two three", "two", "2", "one 2 three"},
                        {"one two three", "two", "TWO", "one TWO three"},
                        {"one two three", "one ", "", "two three"},
                        {"aXbXc", "X", "", "abc"},
                        {"abc", "abc", "", ""},
                        // Longer
                        {"one & two & three", "&", "&amp;", "one &amp; two &amp; three"},
                        {"$HOST", "$HOST", "www.tildeslash.com", "www.tildeslash.com"},
                        {"a\nb\n", "\n", "\r\n", "a\r\nb\r\n"},
                        {"abab", "ab", "xyz", "xyzxyz"},
                        // What is put in is not searched again, so b may contain a
                        {"a.b", ".", "..", "a..b"},
                        {"aa", "a", "aa", "aaaa"},
                        {"abc", "abc", "abcabc", "abcabc"},
                        // Matches are found from the left and do not overlap
                        {"aaa", "aa", "b", "ba"},
                        {"aaa", "aa", "bbb", "bbba"},
                        {"ababa", "aba", "X", "Xba"},
                        {"ababa", "aba", "XXXX", "XXXXba"},
                        // No match: not there, cut short by the end, longer than s, another case
                        {"abc", "x", "y", "abc"},
                        {"abcab", "abd", "x", "abcab"},
                        {"ab", "abc", "x", "ab"},
                        {"abc", "ABC", "x", "abc"},
                };
                for (size_t i = 0; i < sizeof(strings) / sizeof(strings[0]); i++) {
                        char *s = Str_dup(strings[i].s);
                        assert(Str_replace(&s, strings[i].a, strings[i].b) == s);
                        assert(Str_isByteEqual(s, strings[i].replaced));
                        FREE(s);
                }
                // Nothing to replace: *s is returned as it is
                char *s = NULL;
                assert(Str_replace(&s, "a", "b") == NULL);
                char *t = s = Str_dup("");
                assert(Str_replace(&s, "a", "b") == t && ! *s);
                FREE(s);
                t = s = Str_dup("abc");
                assert(Str_replace(&s, NULL, "x") == t);
                assert(Str_replace(&s, "", "x") == t);
                assert(Str_replace(&s, "b", NULL) == t);
                assert(Str_isByteEqual(s, "abc"));
                FREE(s);
                volatile bool thrown = false;
                TRY
                {
                        Str_replace(NULL, "a", "b");
                }
                CATCH(AssertException)
                {
                        thrown = true;
                }
                END_TRY;
                assert(thrown);
                // Every string of up to 7 characters over "ab" and every a of up to 3: as a
                // plain replace, and in the same block unless the result is longer
                static const char *b[] = {"", "x", "xy", "xyz", "xyzxyz", "a", "ab", "bab", "aaaa"};
                for (int i = 0; i < 255; i++) {
                        for (int j = 1; j < 15; j++) {
                                for (size_t k = 0; k < sizeof(b) / sizeof(b[0]); k++) {
                                        char text[8], a[4], expected[STRLEN];
                                        _replaced(expected, _word(text, i), _word(a, j), b[k]);
                                        char *r = Str_dup(text), *before = r;
                                        assert(Str_replace(&r, a, b[k]) == r);
                                        assert(Str_isByteEqual(r, expected));
                                        assert(r == before || strlen(expected) > strlen(text));
                                        FREE(r);
                                }
                        }
                }
        }
        printf("=> Test22: OK\n\n");

        printf("============> Str Tests: OK\n\n");
        return 0;
}


