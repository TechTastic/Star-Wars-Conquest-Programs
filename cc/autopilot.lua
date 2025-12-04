local controller = peripheral.wrap("down")

local function getPosition()
    local x, y, z = controller.position()
    return vector.new(x, y, z)
end

local function jump(target, command)
    command = command or "MANUAL"
    local currentPos = getPosition()
    local distance = target - currentPos
    controller.movement(distance.x, distance.y, distance.Z)
    controller.command(command)
    controller.enable(true)
end

local autopilot = {
    jump = function(self)
        if self.planet then
            if not self.reachedPlanet then
                local planetCenter = self:planetCenter()
                if controller.isInHyperspace() then
                    if not hyper or self:distance() < 500 then
                        jump(planetCenter, "HYPERSPACE")
                    end
                elseif controller.isInSpace() then
                    if hyper then
                        jump(planetCenter, "HYPERSPACE")
                    else
                        jump(planetCenter)
                    end
                    self.reachedPlanet = self:withinPlanet()
                else
                    jump(vector.new(0, 255, 0))
                end
            else
                jump(vector.new(0, -255, 0))
            end
        else
            jump(self.target)
        end
    end,

    distance = function(self)
        return (self.target - getPosition()):length()
    end,

    planetCenter = function(self)
        return vector.new(self.planet.areaInParent.maxX - self.planet.areaInParent.minX, 255, self.planet.areaInParent.maxZ - self.planet.areaInParent.minZ)
    end,

    withinPlanet = function(self)
        local pos = getPosition()
        return pos.x < self.planet.areaInParent.maxX and pos.x > self.planet.areaInParent.minX and pos.z < self.planet.areaInParent.maxZ and pos.z > self.planet.areaInParent.minZ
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
    if getmetatable(position) == nil or getmetatable(position).__name ~= "vector" then 
        error("bad argument #%d (%s expected, got %s)":format(1, "vector", type(position)))
    end
    if planet and type(planet) ~= "table" then 
        error("bad argument #%d (%s expected, got %s)":format(2, "table or nil", type(planet)))
    end
    if hyper and type(hyper) ~= "boolean" then 
        error("bad argument #%d (%s expected, got %s)":format(3, "boolean or nil", type(hyper)))
    end

    local mass, _ = controller.getShipSize()
    hyper = hyper or mass > 3000 -- probably wrong mass for hyperspace
    return setmetatable({planet = planet, target = position, hyper = hyper}, metatable)
end

local function deserialize(path)
end

return {new = new, deserialize = deserialize}