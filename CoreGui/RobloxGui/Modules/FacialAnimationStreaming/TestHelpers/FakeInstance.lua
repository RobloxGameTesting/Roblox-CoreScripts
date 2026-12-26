local createFakeSignal = require(script.Parent.createFakeSignal)

local byClassName = {
	MeshPart = { "MeshPart", "BasePart", "Instance" },
	Part = { "Part", "BasePart", "Instance" },
}

local FakeInstance = {}
FakeInstance.__index = FakeInstance

function FakeInstance.new(className, name)
	return setmetatable({
		ClassName = className,
		Name = name or className,
		Parent = nil,
		_children = {},
		_isDataModelRoot = false,
		DescendantAdded = createFakeSignal(),
		DescendantRemoving = createFakeSignal(),
		AncestryChanged = createFakeSignal(),
		Destroyed = false,
	}, FakeInstance)
end

function FakeInstance.newDataModelRoot()
	local Workspace = FakeInstance.new("Workspace")
	Workspace._isDataModelRoot = true
	return Workspace
end

function FakeInstance:IsA(className): boolean
	if self.ClassName == className then
		return true
	end
	local list = byClassName[self.ClassName]
	if list then
		return table.find(list, className) ~= nil
	end
	return className == "Instance"
end

function FakeInstance:IsDescendantOf(instance): boolean
	local parent = self.Parent
	while parent do
		if parent == instance then
			return true
		end
		if instance == game and parent._isDataModelRoot then
			return true
		end
		parent = parent.Parent
	end
	return false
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

local function forEachAncestor(p, callback) -- 2 equivalent calls inferred from this helper
	local v = p
	while v do
		callback(v)
		v = v.Parent
	end
end

local function fireAncestryChanged(child, p)
	child.AncestryChanged:Fire(child, p)
	for _, descendant in child:GetDescendants() do
		descendant.AncestryChanged:Fire(child, p)
	end
end

function FakeInstance:setParent(parent)
	local parent2 = self.Parent
	if parent2 == parent then
		return
	elseif parent2 then
		local descendants = { self }
		for _, descendant in self:GetDescendants() do
			table.insert(descendants, descendant)
		end

		forEachAncestor(parent2, function(instance) -- inferred equivalent call
			for _, descendant in descendants do
				instance.DescendantRemoving:Fire(descendant)
			end
		end)
		local index = table.find(parent2._children, self)
		if index then
			table.remove(parent2._children, index)
		end
	end

	self.Parent = parent

	if parent then
		table.insert(parent._children, self)
		local descendants = { self }
		for _, descendant in self:GetDescendants() do
			table.insert(descendants, descendant)
		end

		forEachAncestor(parent, function(instance) -- inferred equivalent call
			for _, descendant in descendants do
				instance.DescendantAdded:Fire(descendant)
			end
		end)
	end

	fireAncestryChanged(self, parent)
end

function FakeInstance:Destroy()
	self.Destroyed = true
	self:setParent(nil)
end

return FakeInstance