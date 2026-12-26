local createFakeSignal = require(script.Parent.createFakeSignal)

local byClassName = {
	MeshPart = { "BasePart" },
	Part = { "BasePart" },
	LocalScript = { "BaseScript" },
}

local FakeInstance = {}
FakeInstance.__index = FakeInstance

function FakeInstance.new(className, name)
	return setmetatable({
		ClassName = className,
		Name = name or className,
		Parent = nil,
		_children = {},
		ChildAdded = createFakeSignal(),
		ChildRemoved = createFakeSignal(),
		DescendantAdded = createFakeSignal(),
		DescendantRemoving = createFakeSignal(),
		Changed = createFakeSignal(),
	}, FakeInstance)
end

function FakeInstance:IsA(className): boolean
	if self.ClassName == className or className == "Instance" then
		return true
	end
	local list = byClassName[self.ClassName]
	return list ~= nil and table.find(list, className) ~= nil
end

function FakeInstance:GetChildren()
	return table.clone(self._children)
end

function FakeInstance:GetDescendants()
	local descendants = {}
	for _, child in self._children do
		table.insert(descendants, child)
		for _, descendant in child:GetDescendants() do
			table.insert(descendants, descendant)
		end
	end
	return descendants
end

function FakeInstance:FindFirstChild(name)
	for _, child in self._children do
		if child.Name == name then
			return child
		end
	end
	return nil
end

function FakeInstance:FindFirstChildOfClass(className)
	for _, child in self._children do
		if child.ClassName == className then
			return child
		end
	end
	return nil
end

function FakeInstance:FindFirstChildWhichIsA(className, className2)
	local instances = if className2 then self:GetDescendants() else self._children
	for _, instance in instances do
		if instance:IsA(className) then
			return instance
		end
	end
	return nil
end

local function subtree(child) -- 2 equivalent calls inferred from this helper
	local descendants = { child }
	for _, descendant in child:GetDescendants() do
		table.insert(descendants, descendant)
	end
	return descendants
end

local function forEachAncestor(p, callback) -- 2 equivalent calls inferred from this helper
	while p do
		callback(p)
		p = p.Parent
	end
end

function FakeInstance:setParent(parent)
	local parent2 = self.Parent
	if parent2 == parent then
		return
	end

	if parent2 then
		local descendants = subtree(self) -- inferred equivalent call
		forEachAncestor(parent2, function(instance) -- inferred equivalent call
			for _, descendant in descendants do
				instance.DescendantRemoving:Fire(descendant)
			end
		end)
		table.remove(parent2._children, table.find(parent2._children, self))
		self.Parent = nil
		parent2.ChildRemoved:Fire(self)
	end

	self.Parent = parent

	if parent then
		table.insert(parent._children, self)
		parent.ChildAdded:Fire(self)
		local descendants = subtree(self) -- inferred equivalent call
		forEachAncestor(parent, function(instance) -- inferred equivalent call
			for _, descendant in descendants do
				instance.DescendantAdded:Fire(descendant)
			end
		end)
	end
end

function FakeInstance:setProperty(key, value)
	self[key] = value
	self.Changed:Fire(key)
end

function FakeInstance:Destroy()
	self.Destroyed = true
	self:setParent(nil)
end

return FakeInstance