local timer = {
    tasks = {}
}
timer.__index = timer

function timer.task(ticks, callback, step, progression, ...)
    local self = setmetatable({}, timer)

    self.wait = ticks
    self.progress = 0
    self.active = true
    self.callback = callback
    self.step = step
    self.progression = progression
    self.progressionData = {...}

    table.insert(timer.tasks, self)

    return self
end

function timer.update(dt)
    local tasks = {}
    for i, task in ipairs(timer.tasks) do
        tasks[i] = task
    end

    for _, task in pairs(tasks) do
        if task.active then
            task.progress = task.progress + dt

            if task.step then
                task.step(task.progress)
            end

            if task.progress >= task.wait then
                task:stop()
                if task.callback then
                    task.callback()
                end

                if task.progression then
                    timer.task(task.progression[1], task.progression[2], task.progression[3], unpack(task.progressionData))
                end
            end
        end
    end
end

function timer:timing()
    return self.active and self.progress < self.wait
end

function timer:stop()
    if not self.active then
        return
    end

    self.active = false

    for i = #timer.tasks, 1, -1 do
        if timer.tasks[i] == self then
            table.remove(timer.tasks, i)
            break
        end
    end
end

return timer