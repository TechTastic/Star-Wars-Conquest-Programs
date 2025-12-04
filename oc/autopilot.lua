local component = require("component")
local vector = require("math/vector")

local controller = component.warpdriveShipController

local function getPosition()
    local x, y, z = controller.position()
    return vector.new(x, y, z)
end

local function jump(target)
    local currentPos = getPosition()
    local direction = target - currentPos
    local dist = currentPos:length()
    local jumpVector = direction:normalise() * dist
    controller.movement(jumpVector.x, jumpVector.y, jumpVector.Z)
    controller.enable(true)
end

local autopilot = {
    jump = function(self)
        local withinRange -- determine if close enough to planet
        if self.planet then
            if controller.isInHyperspace() then
                -- "HYPERSPACE" command for enter/exit
                -- If in Hyperspace, exit
            elseif controller.isInSpace() then
                -- If in Space, enter planet
            end
        end
        -- Just travel to coordinate
    end,

    distance = function(self)
        return getPosition():distanceTo(target)
    end,

    serialize = function(self)
    end
}

local metatable = {
    __index = autopilot,
    __len = distance,
    __tostring = serialize
}

local function new(position, planet, hyper)
    if getmetatable(position) ~= vmetatable and getmetatable(position).__name ~= "vector" then 
        error("bad argument #%d (%s expected, got %s)":format(1, "vector", type(position)))
    end
    if planet and type(planet) ~= "string" then 
        error("bad argument #%d (%s expected, got %s)":format(1, "vector or nil", type(planet)))
    end
    if hyper and type(hyper) ~= "boolean" then 
        error("bad argument #%d (%s expected, got %s)":format(1, "boolean or nil", type(hyper)))
    end

    hyper = hyper or false
    return setmetatable({planet = planet, target = position, hyper = hyper}, metatable)
end

local function deserialize(path)
end

return {new = new, deserialize = deserialize}