local TransparencyTweener = {}

local RunService = game:GetService("RunService")

local parent = script.Parent

local class = {}
class.__ClassName = "TransparencyTweener"

function class:__tostring()
	return self.__ClassName .. ": " .. self.MemoryLocation
end

class.__metatable = "The metatable is locked"
function class:__index(key, _)
	if rawget(self, key) then return rawget(self, key) end
	if rawget(class, key) then return rawget(class, key) end

	if key == "Transparency" then
		return rawget(self, "InternalLastTweenPercentage")
	end

	error(key .. " is not a valid member of " .. self.__ClassName)
end
function class:__newindex(key, value)
	if key == "Transparency" then
		self.InternalLastTweenPercentage = value
		self:SetPropertiesToTweenPercentage(value)
		return
	end

	error(key .. " is not a valid member of " .. self.__ClassName)
end

function class:Dump()
	local text = tostring(self)

	for instance, tweenObject in pairs(self.TweenObjects) do
		local text2 = " | "
		if type(instance) == "table" then
			text2 ..= "{{" .. instance:Dump() .. "}}"
		elseif type(instance) == "userdata" then
			text2 ..= instance.Name .. "/" .. instance:GetFullName()
		end

		for k, v in pairs(tweenObject) do
			text2 ..= " [" .. k .. "=" .. string.sub(tostring(v), 1, 4) .. "]"
		end

		text ..= text2
	end

	return text
end

function class:OutputTest()
	print("Test Output for {={" .. self:Dump() .. "}=}")
	for k, tweenObject in pairs(self.TweenObjects) do
		print("TweenObject:", k)
		for k2, v in pairs(tweenObject) do
			print("\t[" .. k2 .. "=" .. string.sub(tostring(v), 1, 4) .. "] Actual:" .. k[k2])
		end
	end
end

function class:RegisterTweenObjectProperty(instance, key, value)
	value = value or instance[key]

	if not self.TweenObjects[instance] then
		self.TweenObjects[instance] = {}
	end

	self.TweenObjects[instance][key] = value

	self:SetObjectPropertyToPercentValue(instance, key, value, self.InternalLastTweenPercentage)
end

function class:UnregisterTweenObject(key)
	self.TweenObjects[key] = nil
end

function class:SetObjectPropertyToPercentValue(instance, key, value: number, tweenPercentage)
	instance[key] = value + (1 - value) * tweenPercentage
end

function class:SetPropertiesToTweenPercentage(propertiesToTweenPercentage)
	for k, tweenObject in pairs(self.TweenObjects) do
		for k2, v in pairs(tweenObject) do
			self:SetObjectPropertyToPercentValue(k, k2, v, propertiesToTweenPercentage)
		end
	end
end

function class:Tween(p: number, propertiesToTweenPercentage, p2)
	if self.Tweening then
		self.QueuedTween = { p, propertiesToTweenPercentage, p2 }
		self.TweenIsQueued = true
		self:CancelTween()
		return
	end
	self.Tweening = true

	local propertiesToTweenPercentage2 = p2

	if propertiesToTweenPercentage2 then
		self:SetPropertiesToTweenPercentage(propertiesToTweenPercentage2)
	else
		propertiesToTweenPercentage2 = self.InternalLastTweenPercentage
	end

	local startTime = tick()
	local sum = startTime + p
	local difference = propertiesToTweenPercentage - propertiesToTweenPercentage2

	local v = 0
	spawn(function()
		local lastTime = tick()
		while lastTime < sum and not self.Canceled do
			v = math.min(math.max((lastTime - startTime) / p, 0), 1)
			local propertiesToTweenPercentage3 = propertiesToTweenPercentage2 + difference * v
			self.InternalLastTweenPercentage = propertiesToTweenPercentage3
			self:SetPropertiesToTweenPercentage(propertiesToTweenPercentage3)

			RunService.RenderStepped:wait()
			lastTime = tick()
		end

		if self.Canceled then
			self.Canceled = false

			if self.TweenIsQueued then
				self.TweenIsQueued = false
				self.Tweening = false
				self:Tween(unpack(self.QueuedTween))
				return
			end
		else
			self.InternalLastTweenPercentage = propertiesToTweenPercentage
			self:SetPropertiesToTweenPercentage(propertiesToTweenPercentage)
		end

		self.Tweening = false
	end)
end

function class:CancelTween()
	self.Canceled = true
end

function TransparencyTweener.new()
	local self = {}
	self.MemoryLocation = tostring(self):match("[0123456789ABCDEF]+")

	self.TweenObjects = setmetatable({}, { __mode = "k" })

	self.Transparency = nil
	self.InternalLastTweenPercentage = 0
	self.Tweening = false
	self.Canceled = false

	self.TweenIsQueued = false
	self.QueuedTween = {}

	return setmetatable(self, class)
end

return TransparencyTweener