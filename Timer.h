#ifndef TIMER_H
#define TIMER_H

#include <chrono>
#include <functional>
#include <thread>

class Timer
{
    std::thread Thread;
    bool Alive = false;
    long CallNumber = -1L;
    long repeat_count = -1L;
    std::chrono::milliseconds sleep_interval = std::chrono::milliseconds(0);
    std::function<void(void)> funct = nullptr;

    void SleepAndRun()
    {
        std::this_thread::sleep_for(sleep_interval);
        if (Alive && funct)
            funct();
    }

    void ThreadFunc()
    {
        if (CallNumber == Infinite)
        {
            while (Alive)
                SleepAndRun();
        }
        else
        {
            while (repeat_count > 0 && Alive)
            {
                --repeat_count;
                SleepAndRun();
            }
            Alive = false;
        }
    }

public:
    static const long Infinite = -1L;

    Timer() {}

    Timer(const std::function<void(void)> &f)
        : funct(f)
    {
    }

    Timer(const std::function<void(void)> &f, const unsigned long &i, const long repeat = Timer::Infinite)
        : CallNumber(repeat), sleep_interval(std::chrono::milliseconds(i)), funct(f)
    {
    }

    ~Timer()
    {
        Stop();
    }

    void Start(bool Async = true)
    {
        if (isAlive())
            return;

        if (Thread.joinable())
            Thread.join();

        Alive = true;
        repeat_count = CallNumber;

        if (Async)
            Thread = std::thread(&Timer::ThreadFunc, this);
        else
            ThreadFunc();
    }

    void Stop()
    {
        Alive = false;
        if (Thread.joinable())
        {
            if (Thread.get_id() == std::this_thread::get_id())
                Thread.detach();
            else
                Thread.join();
        }
    }

    void SetFunction(const std::function<void(void)> &f)
    {
        funct = f;
    }

    bool isAlive() const
    {
        return Alive;
    }

    void RepeatCount(const long r)
    {
        if (Alive)
            return;
        CallNumber = r;
    }

    long GetLeftCount() const
    {
        return repeat_count;
    }

    long RepeatCount() const
    {
        return CallNumber;
    }

    void SetInterval(const unsigned long &i)
    {
        if (Alive)
            return;
        sleep_interval = std::chrono::milliseconds(i);
    }

    unsigned long Interval() const
    {
        return static_cast<unsigned long>(sleep_interval.count());
    }

    const std::function<void(void)> &Function() const
    {
        return funct;
    }
};

#endif // TIMER_H
