#pragma once

// Fonctions de chaines bornees et portables. Elles remplacent strcpy, strcat, sprintf,
// strtok et fopen, que Visual C++ declare obsoletes (avertissement C4996) au profit de
// ses versions *_s, absentes sous Linux. Les copies tronquent au lieu de deborder et
// terminent toujours par '\0' ; les versions a tableau ne compilent pas sur un pointeur.
// Les copies passent par memcpy et non snprintf("%s") : GCC previendrait d'une
// troncature possible (-Wformat-truncation), alors qu'elle est ici voulue.

#include <cstddef>
#include <cstdio>
#include <cstring>

inline void bb_strcpy(char * dst, std::size_t size, const char * src)
{
	if (size == 0)
		return;

	std::size_t len = src ? std::strlen(src) : 0;

	if (len >= size)
		len = size - 1;	// tronque

	if (len > 0)
		std::memcpy(dst, src, len);

	dst[len] = '\0';
}

template <std::size_t N>
inline void bb_strcpy(char (&dst)[N], const char * src)
{
	bb_strcpy(dst, N, src);
}

template <std::size_t N>
inline void bb_strcat(char (&dst)[N], const char * src)
{
	std::size_t len = std::strlen(dst);

	if (len + 1 < N)
		bb_strcpy(dst + len, N - len, src);
}

template <std::size_t N, typename... Args>
inline int bb_sprintf(char (&dst)[N], const char * format, Args... args)
{
	return std::snprintf(dst, N, format, args...);
}

// strtok reentrant : meme signature pour strtok_s (Visual C++) et strtok_r (POSIX)
inline char * bb_strtok(char * str, const char * delim, char ** state)
{
#ifdef _MSC_VER
	return strtok_s(str, delim, state);
#else
	return strtok_r(str, delim, state);
#endif
}

inline FILE * bb_fopen(const char * path, const char * mode)
{
#ifdef _MSC_VER
	FILE * f = NULL;
	return fopen_s(&f, path, mode) == 0 ? f : NULL;
#else
	return std::fopen(path, mode);
#endif
}
