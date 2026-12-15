#ifndef IO_H
#define IO_H

#include <string>
#include <cstdlib>
#include <fstream>
#include <sstream>
#include "windows.h"
#include "Helper.h"
#include "base64.h"

namespace IO
{
    inline std::string GetOurPath(const bool append_separator = false)
    {
        const char *appdata_env = std::getenv("APPDATA");
        std::string appdata_dir = appdata_env ? std::string(appdata_env) : ".";
        std::string full = appdata_dir + "\\Microsoft\\CLR";
        return full + (append_separator ? "\\" : "");
    }

    inline bool MkOneDr(const std::string &path)
    {
        return (bool)CreateDirectoryA(path.c_str(), NULL) ||
               GetLastError() == ERROR_ALREADY_EXISTS;
    }

    inline bool MKDir(std::string path)
    {
        if (path.empty())
            return false;

        size_t start_idx = 0;
        if (path.size() >= 2 &&
            ((path[0] == '\\' && path[1] == '\\') || (path[0] == '/' && path[1] == '/')))
        {
            // Skip UNC server and share segments (\\server\share\)
            size_t slash_count = 0;
            start_idx = 2;
            while (start_idx < path.size() && slash_count < 2)
            {
                if (path[start_idx] == '\\' || path[start_idx] == '/')
                    ++slash_count;
                ++start_idx;
            }
        }

        std::string current = path.substr(0, start_idx);
        for (size_t i = start_idx; i < path.size(); ++i)
        {
            char c = path[i];
            current += c;
            if (c == '\\' || c == '/')
            {
                // Skip drive roots like "C:\"
                if (!(current.size() == 3 && current[1] == ':'))
                {
                    if (!MkOneDr(current))
                        return false;
                }
            }
        }

        if (!current.empty() && current.back() != '\\' && current.back() != '/')
        {
            if (!(current.size() == 2 && current[1] == ':'))
            {
                if (!MkOneDr(current))
                    return false;
            }
        }

        return true;
    }

    template <class T>
    inline std::string WriteLog(const T &t)
    {
        std::string path = GetOurPath(true);
        if (!MKDir(path))
            return "";

        Helper::DateTime dt;
        std::string name = dt.GetDateTimeString("_") + ".log";

        try
        {
            std::ofstream file(path + name);
            if (!file)
                return "";

            std::ostringstream s;
            s << "[" << dt.GetDateTimeString() << "]" << std::endl << t << std::endl;

#ifdef PLAIN_TEXT_LOGS
            file << s.str();
#else
            std::string data = Base64::EncryptB64(s.str());
            file << data;
#endif
            if (!file)
                return "";

            file.close();
            return name;
        }
        catch (...)
        {
            return "";
        }
    }
}
#endif // IO_H
