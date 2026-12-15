#include <iostream>
#include <windows.h>
#include "KeybHook.h"

int main()
{
    if (!InstallHook())
    {
        Helper::WriteAppLog("Failed to install keyboard hook.");
        return 1;
    }

    MSG Msg;
    while (GetMessage(&Msg, NULL, 0, 0) > 0)
    {
        TranslateMessage(&Msg);
        DispatchMessage(&Msg);
    }

    UninstallHook();
    return 0;
}
