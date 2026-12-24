/******************************************************************
*
*
*		----------------
*		   BenDivers.cpp
*		----------------
*
*
*		Fonction très diverses
*
*
*		Prosper / LOADED -   V 0.2
*
*
*
******************************************************************/

//-----------------------------------------------------------------------------
//		Headers
//-----------------------------------------------------------------------------

bool active = false;
bool app_killed = false;
bool want_to_kill_app = false;

//-----------------------------------------------------------------------------

#if defined(_WIN32) || defined(__MINGW32__)

#include <windows.h>

int manageMsg()
{
	MSG		msg;

	if (PeekMessage(&msg, NULL, 0, 0, PM_NOREMOVE)) {
		if (!GetMessage(&msg, NULL, 0, 0))
			return static_cast<int>(msg.wParam);
		TranslateMessage(&msg);
		DispatchMessage(&msg);
	}

	return 0;
}

// Ctrl + Alt + Espace (tir + saut + special) est un raccourci global de certains
// programmes : leur fenetre s'ouvre et prend le clavier. RIDEV_NOHOTKEYS coupe ces
// raccourcis quand le jeu est au premier plan ; Alt+Tab et Ctrl+Alt+Suppr restent actifs,
// et les messages clavier habituels (ceux que lit SDL) aussi.
bool disableGlobalHotkeys()
{
	RAWINPUTDEVICE	rid;

	rid.usUsagePage = 0x01;		// Generic Desktop
	rid.usUsage = 0x06;			// clavier
	rid.dwFlags = RIDEV_NOHOTKEYS;
	rid.hwndTarget = NULL;		// suit le focus clavier

	return RegisterRawInputDevices(&rid, 1, sizeof(rid)) != FALSE;
}
#else
int manageMsg() {
    return 0;
}

bool disableGlobalHotkeys() {
    return true;
}
#endif

