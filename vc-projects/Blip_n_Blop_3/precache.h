
#ifndef _Precache_
#define _Precache_

#include <stdio.h>

// Devait lire le fichier une fois pour le mettre dans le cache du systeme avant le vrai
// chargement (utile sur les CD-ROM de 2002). Elle n'a jamais rien lu : fseek() renvoie 0
// en cas de succes, pas la taille du fichier, donc la lecture etait sautee. Gardee vide :
// les systemes d'aujourd'hui mettent les fichiers en cache tout seuls.
inline void Precache(const char *)
{
}

#endif