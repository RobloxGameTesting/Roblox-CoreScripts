local ObjectPool = {}

local class = {}
class.__index = class

function class:GetInstance(className)
	if self.InstancePoolsByClass[className] == nil then
		self.InstancePoolsByClass[className] = {}
	end
	local len = #self.InstancePoolsByClass[className]
	if len > 0 then
		local entry = self.InstancePoolsByClass[className][len]
		table.remove(self.InstancePoolsByClass[className])
		return entry
	end
	return Instance.new(className)
end

function class:ReturnInstance(instance)
	if self.InstancePoolsByClass[instance.ClassName] == nil then
		self.InstancePoolsByClass[instance.ClassName] = {}
	end
	if #self.InstancePoolsByClass[instance.ClassName] < self.PoolSizePerType then
		table.insert(self.InstancePoolsByClass[instance.ClassName], instance)
	else
		instance:Destroy()
	end
end

function ObjectPool.new(poolSizePerType)
	local objectPool = setmetatable({}, class)
	objectPool.InstancePoolsByClass = {}
	objectPool.Name = "ObjectPool"
	objectPool.PoolSizePerType = poolSizePerType

	return objectPool
end

return ObjectPool