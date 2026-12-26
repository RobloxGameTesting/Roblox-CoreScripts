local ViewRecyclerRoblox = script:FindFirstAncestor("ViewRecyclerRoblox")

local ReparentableHost = require(ViewRecyclerRoblox.RobloxAdapter.ReparentableHost)
local transparentFrame = require(ViewRecyclerRoblox.RobloxAdapter.transparentFrame)

local VacantHosts = {}

local object = setmetatable({}, { __mode = "k" })

function VacantHosts.register(key, p)
	object[key] = p
end

function VacantHosts.forScope(key)
	local entry = object[key]
	assert(
		entry ~= nil,
		"ViewRecycler: the Recycling scope has no place for Vacant Hosts; create it with RobloxAdapter.createRecyclingScope"
	)

	return entry
end

local function scaleOf(instance)
	local v = 1
	while instance ~= nil do
		local uiScale = instance:FindFirstChildOfClass("UIScale")
		if uiScale ~= nil then
			v *= uiScale.Scale
		end
		instance = instance.Parent
	end
	return v
end

local function hide(guiObject) -- 2 equivalent calls inferred from this helper
	ReparentableHost.clearSelection(guiObject)
	if guiObject.Visible then
		guiObject.Visible = false
	end
end

function VacantHosts.new()
	local ViewRecyclerVacantHosts = transparentFrame("ViewRecyclerVacantHosts")
	ViewRecyclerVacantHosts.Size = UDim2.fromScale(1, 1)
	ViewRecyclerVacantHosts.Visible = false

	local parents = {}
	local object = setmetatable({}, { __mode = "k" })

	local function frameFor(scale: number)
		if math.abs(scale - 1) < 1e-6 then
			return ViewRecyclerVacantHosts
		end
		local text = string.format("%.6f", scale)
		local parent = parents[text]
		if parent == nil then
			parent = transparentFrame("Scaled")
			parent.Size = UDim2.fromScale(1, 1)
			local uiScale = Instance.new("UIScale")
			uiScale.Scale = scale
			uiScale.Parent = parent
			parent.Parent = ViewRecyclerVacantHosts
			parents[text] = parent
		end
		return parent
	end

	local function hold(guiObjects)
		local hasLayerCollector = ViewRecyclerVacantHosts:FindFirstAncestorWhichIsA("LayerCollector") ~= nil
		local scaled = scaleOf(ViewRecyclerVacantHosts)

		local vectors = table.create(#guiObjects)
		local list = table.create(#guiObjects)
		for k, guiObject in guiObjects do
			object[guiObject] = nil
			hide(guiObject) -- inferred equivalent call
			if guiObject:FindFirstAncestorWhichIsA("LayerCollector") == nil then
				vectors[k] = false
			elseif hasLayerCollector then
				vectors[k] = guiObject.AbsoluteSize / scaleOf(guiObject)
				list[k] = scaleOf(guiObject.Parent) / scaled
			end
		end
		for k, guiObject in guiObjects do
			local vector = vectors[k]
			if vector == false then
				guiObject.Position = UDim2.new()
				guiObject.Parent = ViewRecyclerVacantHosts
			elseif vector ~= nil then
				guiObject.Position = UDim2.new()
				guiObject.Size = UDim2.fromOffset(vector.X, vector.Y)
				guiObject.Parent = frameFor(list[k])
			end
		end
	end

	return {
		setParent = function(parent)
			if ViewRecyclerVacantHosts.Parent ~= parent then
				ViewRecyclerVacantHosts.Parent = parent
			end
		end,
		leave = function(guiObject)
			hide(guiObject) -- inferred equivalent call
			object[guiObject] = true
		end,
		reclaim = function(key)
			object[key] = nil
		end,
		evacuate = function(callback)
			local keys = {}
			for key in object do
				local parent = key.Parent
				if parent ~= nil and callback(parent) then
					table.insert(keys, key)
				end
			end
			if #keys > 0 then
				hold(keys)
			end
		end,
		hold = hold,
		destroy = function()
			ViewRecyclerVacantHosts:Destroy()
			table.clear(parents)
			table.clear(object)
		end,
	}
end

return VacantHosts