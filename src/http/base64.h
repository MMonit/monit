/*
 * Copyright (C) Tildeslash Ltd. All rights reserved.
 *
 * This program is free software: you can redistribute it and/or modify
 * it under the terms of the GNU Affero General Public License version 3.
 *
 * This program is distributed in the hope that it will be useful,
 * but WITHOUT ANY WARRANTY; without even the implied warranty of
 * MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
 * GNU General Public License for more details.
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


#ifndef BASE64_H
#define BASE64_H

#include "config.h"


/**
 * Decode the base64 encoded string 'src' into the memory pointed to by
 * 'dest'. The dest buffer is <b>not</b> NUL terminated. Characters that
 * are not base64 are skipped.
 * @param dest Pointer to memory for holding the decoded data. It must
 * have room for 3 bytes for every 4 characters of src, rounded up to a
 * whole group: (strlen(src) + 3) / 4 * 3
 * @param src A base64 encoded string.
 * @return the number of bytes written to dest, 0 if src is NULL or has
 * no base64 characters
 */
size_t base64_decode(unsigned char *dest, const char *src);


/**
 * Base64 encode 'size' bytes of 'src'. The caller must free the
 * returned string.
 * @param size The number of bytes in src to encode. If 0, src is taken
 * as a string and its length is used
 * @param src The data to encode
 * @return the encoded string, or NULL if src is NULL
 */
char  *base64_encode(size_t size, unsigned char *src);

#endif
