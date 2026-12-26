local SplitPane = script:FindFirstAncestor("SplitPane")
local parent = SplitPane.Parent

local GuiService = game:GetService("GuiService")

local React = require(parent.React)
local SignalsReact = require(parent.SignalsReact)
local SplitPaneStore = require(script.Parent.Parent.Stores.SplitPaneStore)

local FocusNavigationUtils = require(parent.FocusNavigationUtils)
local FocusNavigableSurfaceIdentifierEnum = FocusNavigationUtils.FocusNavigableSurfaceIdentifierEnum
local useRegistryEntry = FocusNavigationUtils.FocusNavigableSurfaceRegistry.useRegistryEntry

local function getSelectionGroupRowContainer(selectedCoreObject)
	local parent = selectedCoreObject.Parent
	while parent ~= nil do
		if parent:IsA("ScrollingFrame") then
			return parent
		end
		if parent:IsA("GuiObject") and parent.SelectionGroup then
			return parent
		end
		parent = parent.Parent
	end

	return nil
end

local function getRowBandContainer(selectedCoreObject, current)
	local y = selectedCoreObject.AbsolutePosition.Y
	local y2 = y + selectedCoreObject.AbsoluteSize.Y
	local y3 = selectedCoreObject.AbsoluteSize.Y

	local rowBandContainer
	local parent = selectedCoreObject.Parent
	while parent ~= nil and parent ~= current and parent:IsA("GuiObject") do
		local parent2 = parent
		local y4 = parent2.AbsolutePosition.Y
		local y5 = y4 + parent2.AbsoluteSize.Y
		if y4 < y - y3 or y5 > y2 + y3 then
			break
		end
		rowBandContainer = parent2
		parent = parent2.Parent
	end
	return rowBandContainer
end

local function getFocusRowContainer(selectedCoreObject, ancestor, current) -- 1 equivalent call inferred from this helper
	if ancestor ~= nil and selectedCoreObject:IsDescendantOf(ancestor) then
		return ancestor
	end

	if selectedCoreObject:FindFirstAncestorWhichIsA("ScrollingFrame") ~= nil then
		return getSelectionGroupRowContainer(selectedCoreObject)
	end

	return getRowBandContainer(selectedCoreObject, current)
end

local function hasSelectableToTheRight(selectedCoreObject, focusRowContainer): boolean
	local x = selectedCoreObject.AbsolutePosition.X
	local y = selectedCoreObject.AbsolutePosition.Y
	local y2 = y + selectedCoreObject.AbsoluteSize.Y

	for _, guiObject in focusRowContainer:GetDescendants() do
		if
			guiObject ~= selectedCoreObject
			and guiObject:IsA("GuiObject")
			and guiObject.Selectable
			and guiObject.Visible
		then
			local x2 = guiObject.AbsolutePosition.X
			local y3 = guiObject.AbsolutePosition.Y
			local y4 = y3 + guiObject.AbsoluteSize.Y
			if y4 > y and y3 < y2 and x2 > x + 2 then
				return true
			end
		end
	end

	return false
end

local function useSplitPaneFocusNavBridge(p)
	local store = SplitPaneStore.getStore()
	local signalState = SignalsReact.useSignalState(store.getSupportPaneEntryTarget)

	local registryEntry = useRegistryEntry(FocusNavigableSurfaceIdentifierEnum.HeaderView)

	local ref = React.useRef(nil)

	React.useEffect(
		function()
			local function clearOverride() -- 4 equivalent calls inferred from this helper
				local current = ref.current
				if current ~= nil then
					if current.object.NextSelectionRight == current.target then
						current.object.NextSelectionRight = nil
					end
					ref.current = nil
				end
			end

			local function onSelectedCoreObjectChanged()
				local isSplitEnabled = store.getIsSplitEnabled(false)
				local current = p.current
				local selectedCoreObject = GuiService.SelectedCoreObject

				if
					not isSplitEnabled
					or selectedCoreObject == nil
					or current == nil
					or signalState == nil
					or not selectedCoreObject:IsDescendantOf(current)
				then
					clearOverride() -- inferred equivalent call

					return
				end

				local focusRowContainer = getFocusRowContainer(selectedCoreObject, registryEntry, current) -- inferred equivalent call
				local flag = focusRowContainer ~= nil
					and not hasSelectableToTheRight(selectedCoreObject, focusRowContainer)

				if flag then
					local refCurrent = ref.current
					if refCurrent ~= nil and refCurrent.object ~= selectedCoreObject then
						clearOverride() -- inferred equivalent call
					end

					if selectedCoreObject.NextSelectionRight == nil then
						selectedCoreObject.NextSelectionRight = signalState
						ref.current = {
							object = selectedCoreObject,
							target = signalState,
						}
					end
				else
					clearOverride() -- inferred equivalent call
				end
			end

			onSelectedCoreObjectChanged()
			local selectedCoreObjectChangedConnection = GuiService:GetPropertyChangedSignal("SelectedCoreObject")
				:Connect(onSelectedCoreObjectChanged)

			return function()
				selectedCoreObjectChangedConnection:Disconnect()
				clearOverride() -- inferred equivalent call
			end
		end,
		{
			registryEntry,
			signalState,
			p,
		}
	)
end

return useSplitPaneFocusNavBridge