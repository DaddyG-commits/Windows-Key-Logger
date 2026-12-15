#ifndef HELPER_H
#define HELPER_H

#include <ctime>
#include <fstream>
#include <sstream>
#include <string>

namespace Helper
{
    template <class T>
    inline std::string ToString(const T &e)
    {
        std::ostringstream s;
        s << e;
        return s.str();
    }

    struct DateTime
    {
        inline DateTime()
        {
            time_t ms = std::time(nullptr);
            struct tm info{};

#if defined(_WIN32) || defined(_WIN64)
            const bool ok = (localtime_s(&info, &ms) == 0);
#else
            const bool ok = (localtime_r(&ms, &info) != nullptr);
#endif

            if (ok)
            {
                D = info.tm_mday;
                m = info.tm_mon + 1;
                y = 1900 + info.tm_year;
                H = info.tm_hour;
                M = info.tm_min;
                S = info.tm_sec;
            }
            else
            {
                D = 0;
                m = 0;
                y = 0;
                H = 0;
                M = 0;
                S = 0;
            }
        }

        inline DateTime(int D, int m, int y, int H, int M, int S)
            : D(D), m(m), y(y), H(H), M(M), S(S)
        {
        }

        inline DateTime(int D, int m, int y)
            : D(D), m(m), y(y), H(0), M(0), S(0)
        {
        }

        inline DateTime Now() const
        {
            return DateTime();
        }

        int D = 0, m = 0, y = 0, H = 0, M = 0, S = 0;

        inline std::string GetDateString() const
        {
            return std::string(D < 10 ? "0" : "") + ToString(D) +
                   std::string(m < 10 ? ".0" : ".") + ToString(m) + "." +
                   ToString(y);
        }

        inline std::string GetTimeString(const std::string &sep = ":") const
        {
            return std::string(H < 10 ? "0" : "") + ToString(H) + sep +
                   std::string(M < 10 ? "0" : "") + ToString(M) + sep +
                   std::string(S < 10 ? "0" : "") + ToString(S);
        }

        inline std::string GetDateTimeString(const std::string &sep = ":") const
        {
            return GetDateString() + " " + GetTimeString(sep);
        }
    };

    inline void WriteAppLog(const std::string &s, const std::string &log_path = "AppLog.txt")
    {
        std::ofstream file(log_path, std::ios::app);
        if (!file.is_open())
            return;

        file << "[" << DateTime().GetDateTimeString() << "]"
             << "\n" << s << "\n\n";
    }
}

#endif // HELPER_H
