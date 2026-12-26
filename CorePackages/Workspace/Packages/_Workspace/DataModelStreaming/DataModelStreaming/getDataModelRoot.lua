local CoreGui = game:GetService("CoreGui")
local GuiService = game:GetService("GuiService")
local getInstanceProperties = require(script.Parent.getInstanceProperties)

local function hasGuiBase2dChildren(instance): boolean
	if instance == nil then
		return false
	end

	for _, guiBase2d in instance:GetChildren() do
		if guiBase2d:IsA("GuiBase2d") then
			return true
		end

		if hasGuiBase2dChildren(guiBase2d) then
			return true
		end
	end

	return false
end

local function getDataModelNode(instance, p)
	if instance == nil then
		return nil
	end

	local isFolder = instance:IsA("Folder")
	local isGuiBase2d = instance:IsA("GuiBase2d")

	if not isFolder and not isGuiBase2d then
		return nil
	end

	if isFolder and not hasGuiBase2dChildren(instance) then
		return nil
	end

	local children = {}
	for _, child in instance:GetChildren() do
		local dataModelNode = getDataModelNode(child, p)
		if dataModelNode ~= nil then
			table.insert(children, dataModelNode)
		end
	end

	return {
		Children = children,
		Properties = getInstanceProperties(instance, p),
	}
end

local function getDataModelRoot(p)
	local viewport = { 0, 0 }
	local currentCamera = game.Workspace.CurrentCamera
	if currentCamera then
		viewport = { currentCamera.ViewportSize.X, currentCamera.ViewportSize.Y }
	end

	local children = {}
	for _, child in CoreGui:GetChildren() do
		local dataModelNode = getDataModelNode(child, p)
		if dataModelNode ~= nil then
			table.insert(children, dataModelNode)
		end
	end

	local topLeftInset, bottomRightInset = GuiService:GetGuiInset()
	return {
		Children = children,
		Properties = {
			Viewport = viewport,
			Name = "CoreGui",
			GuiInset = { topLeftInset.X, topLeftInset.Y, bottomRightInset.X, bottomRightInset.Y },
		},
	}
end

return getDataModelRoot