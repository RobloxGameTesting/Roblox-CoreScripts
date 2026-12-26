local CoreGui = game:GetService("CoreGui")
local GuiService = game:GetService("GuiService")

local AbuseReportMenu = script:FindFirstAncestor("AbuseReportMenu")
local CorePackages = game:GetService("CorePackages")

local Roact = require(CorePackages.Packages.Roact)

local Constants = require(AbuseReportMenu.Components.Constants)
local ModalBaseSelectorDialog = require(AbuseReportMenu.Components.ModalBaseSelectorDialog)

local FFlagHideShortcutsOnReportDropdown = require(AbuseReportMenu.Flags.FFlagHideShortcutsOnReportDropdown)

local isInExperienceUIVREnabled = require(CorePackages.Workspace.Packages.SharedExperimentDefinition).isInExperienceUIVREnabled

local isSpatial
local UIManager
local panelType
if isInExperienceUIVREnabled then
	isSpatial = require(CorePackages.Workspace.Packages.AppCommonLib).isSpatial

	local VrSpatialUi = require(CorePackages.Workspace.Packages.VrSpatialUi)
	UIManager = VrSpatialUi.UIManager
	panelType = VrSpatialUi.Constants.PanelType
end

local state = {
	modalSelectorHandle = nil,
	modalSelectorFrame = nil,
	modalSelectorScreenGui = nil,
}

local function unmountModalSelector()
	if state.modalSelectorHandle ~= nil then
		Roact.unmount(state.modalSelectorHandle)
		state.modalSelectorHandle = nil
	end

	if isInExperienceUIVREnabled then
		if state.modalSelectorFrame ~= nil then
			state.modalSelectorFrame.Parent = nil
			state.modalSelectorFrame = nil
		end

		if state.modalSelectorScreenGui ~= nil then
			state.modalSelectorScreenGui = nil
		end
	elseif state.modalSelectorScreenGui ~= nil then
		state.modalSelectorFrame.Parent = nil
		state.modalSelectorFrame = nil
		state.modalSelectorScreenGui = nil
	end
end

local function mountModalSelector(viewportHeight, viewportWidth, cellData, onSelect, onClose, callback)
	local guiInset = GuiService:GetGuiInset()
	if isInExperienceUIVREnabled and isSpatial() then
		local panelObject = UIManager.getInstance():getPanelObject(panelType.MoreMenu)
		local frame = Instance.new("Frame")
		frame.BackgroundTransparency = 1
		frame.Position = UDim2.new(0, 0, 0, 0)
		frame.Size = UDim2.new(1, 0, 1, 0)
		frame.ZIndex = 10
		frame.Parent = panelObject
		state.modalSelectorFrame = frame
	elseif not state.modalSelectorScreenGui then
		local modalSelectorDialogGui = Instance.new("ScreenGui")
		modalSelectorDialogGui.Name = "ModalSelectorDialogGui"
		modalSelectorDialogGui.DisplayOrder = 7
		modalSelectorDialogGui.Enabled = true
		modalSelectorDialogGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
		modalSelectorDialogGui.Parent = CoreGui:FindFirstChild(Constants.AbuseReportMenuPlaceholderFrame, true)

		state.modalSelectorScreenGui = modalSelectorDialogGui

		local frame = Instance.new("Frame")
		frame.BackgroundTransparency = 1
		frame.Position = UDim2.new(0, 0, 0, -guiInset.Y)
		frame.Size = UDim2.new(1, 0, 1, guiInset.Y)
		frame.Parent = state.modalSelectorScreenGui

		state.modalSelectorFrame = frame
	end

	if FFlagHideShortcutsOnReportDropdown and callback ~= nil then
		callback()
	end

	local element = Roact.createElement(ModalBaseSelectorDialog, {
		isShown = true,
		cellData = cellData,
		viewportHeight = viewportHeight,
		viewportWidth = viewportWidth,
		onSelect = onSelect,
		onClose = onClose,
	})

	state.modalSelectorHandle = Roact.mount(element, state.modalSelectorFrame, "ModalSelectorDialog")
end

return {
	mountModalSelector = mountModalSelector,
	unmountModalSelector = unmountModalSelector,
}