local FFlagViewRecyclerReact084 = require(script:FindFirstAncestor("ViewRecyclerRoblox").Flags).FFlagViewRecyclerReact084
local ViewRecyclerRoblox = script:FindFirstAncestor("ViewRecyclerRoblox")

local SlotGeometry = require(ViewRecyclerRoblox.RobloxAdapter.SlotGeometry)
local GuiService = game:GetService("GuiService")

local ReparentableHost = {}

function ReparentableHost.clearSelection(ancestor)
	local selectedObject = GuiService.SelectedObject
	if selectedObject ~= nil and (selectedObject == ancestor or selectedObject:IsDescendantOf(ancestor)) then
		GuiService.SelectedObject = nil
	end
end

function ReparentableHost.create(name: string)
	local frame = Instance.new("Frame")
	frame.Name = name
	frame.BackgroundTransparency = 1
	frame.BorderSizePixel = 0
	frame.Position = UDim2.new()
	frame.Size = UDim2.new()
	return frame
end

function ReparentableHost.place(instance, p)
	instance.AutomaticSize = p.automaticSize

	if FFlagViewRecyclerReact084 then
		instance.Position = UDim2.new()
	end
	instance.Size = SlotGeometry.getHostSize(p.automaticSize)
	instance.Parent = p.placeholder
end

function ReparentableHost.detach(instance)
	ReparentableHost.clearSelection(instance)
	instance.Parent = nil
end

function ReparentableHost.destroy(instance)
	ReparentableHost.detach(instance)
	instance:Destroy()
end

return ReparentableHost