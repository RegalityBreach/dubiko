local utf8 = require("utf8")
local loader = require("modules/loader")

local wintoes = {}
wintoes.__index = wintoes

function wintoes.new()
    local self = setmetatable({}, wintoes)

    self.power = true
    self.memory = {
        hostname = "wintoes",
        motd = "Wintoes command prompt version 0.0.1"
    }
    self.terminal = {
        backlog = {self.memory.motd},
        entry = "%s ~> ",
        current = ""
    }
    self.commands = {
        {
            aliases = {"clear"},
            func = function(self, args)
                if #args > 0 then
                    self:print("This command does not need any arguments.")
                    return
                end

                self.terminal.backlog = {}
            end,
        },
        {
            aliases = {"spam"},
            func = function(self, args)
                self.task = {task=function() self:print("spam ! ! !") end}
            end,
        },
        {
            aliases = {"system"},
            func = function(self, args)
                if args[1] == "hostname" then
                    if #args > 2 then
                        self:print("system hostname requires at most 2 arguments.")
                        return
                    end

                    self.memory.hostname = args[2] or "wintoes"
                elseif args[1] == "motd" then
                    if #args < 2 then
                        self:print("system motd requires at least 2 arguments.")
                        return
                    end

                    local motd = ""

                    for i=2, #args do
                        motd = motd..args[i]

                        if i ~= #args then motd = motd.." " end
                    end

                    self.memory.motd = motd
                    self:print(motd)
                end
            end,
        },
        {
            aliases = {"motd"},
            func = function(self, args)
                self:print(self.memory.motd or "No MOTD set.")
            end
        },
        {
            aliases = {"funky"},
            func = function(self, args)
                if #args < 1 then
                    self:print("funky what")
                    return
                elseif #args > 1 then
                    self:print("you're doing too much funky")
                    return
                end

                if args[1]:match("eh+") then
                    self.task = {task=function() self:print("FUNKY "..args[1]:upper()) end}
                end
            end
        },
    }

    return self
end

function wintoes:getTerminalEntries(name)
    if not self.power then return end

    local entries = {}

    for _, log in ipairs(self.terminal.backlog) do
        table.insert(entries, log)
    end

    if not self.task then
        table.insert(entries, string.format(self.terminal.entry, self.memory.hostname)..self.terminal.current)
    end

    return entries
end

function wintoes:split(str, separator)
    assert(separator ~= "", "separator cannot be empty")

    local result = {}
    local start = 1

    while true do
        local first, last = str:find(separator, start, true)

        if not first then
            table.insert(result, str:sub(start))
            break
        end

        table.insert(result, str:sub(start, first - 1))
        start = last + 1
    end

    return result
end

function wintoes:print(text)
    if not self.power then return end

    table.insert(self.terminal.backlog, text)
end

function wintoes:command(plain)
    if not self.power then return end
    if plain:gsub("%s", "") == "" then return end

    local args = self:split(plain, " ")
    local alias = args[1]

    table.remove(args, 1)

    local found = false

    for _, cmd in ipairs(self.commands) do
        for _, a in ipairs(cmd.aliases) do
            if a == alias then
                found = true
                cmd.func(self, args)
            end
        end
    end

    if not found then self:print("No recognizable command found: \""..alias.."\"") end
end

function wintoes:update(dt)
    if not self.power then return end
    while #self.terminal.backlog > 31 do
        table.remove(self.terminal.backlog, 1)
    end

    if self.task then
        if self.task.task then self.task.task() end
    end
end

function wintoes:input(input)
    if not self.power then return end
    if input == "backspace" then
        if self.task then
            self.task = nil
            return
        end

        -- get the byte offset to the last UTF-8 character in the string.
        local byteoffset = utf8.offset(self.terminal.current, -1)

        if byteoffset then
            -- remove the last UTF-8 character.
            -- string.sub operates on bytes rather than UTF-8 characters, so we couldn't do string.sub(text, 1, -2).
            self.terminal.current = string.sub(self.terminal.current, 1, byteoffset - 1)
        end

        return
    elseif input == "return" then
        local new = string.format(self.terminal.entry, self.memory.hostname)..self.terminal.current
        table.insert(self.terminal.backlog, new)
        self:command(self.terminal.current)
        self.terminal.current = ""

        return
    end

    self.terminal.current = self.terminal.current..input
end

return wintoes