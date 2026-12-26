local SearchResults = script:FindFirstAncestor("SearchResults")
local parent = SearchResults.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local SignalsReact = require(parent.SignalsReact)
local RoactGamepad = require(parent.RoactGamepad)
local SduiSharedUtilities = require(parent.SduiSharedUtilities)
local SduiFeatureEntryPoint = SduiSharedUtilities.SduiFeatureEntryPoint
local useUiStatus = SduiSharedUtilities.useUiStatus
local getSduiApiStore = SduiSharedUtilities.getSduiApiStore

local getSearchAutocompleteConfigKey = require(script.Parent.getSearchAutocompleteConfigKey)
local getTopmostFocusableDescendant = require(script.Parent.getTopmostFocusableDescendant)
local SearchAutocompleteSurface = require(script.Parent.SearchAutocompleteSurface)

local useTokens = Foundation.Hooks.useTokens

local function getDisplayedPrefix(current: string, prefix: string, uiStatus: string?, flag: boolean): string -- 1 equivalent call inferred from this helper
	if prefix == "" then
		return ""
	end

	if current == "" or uiStatus == "Error" or uiStatus == "Resolved" and not flag then
		return prefix
	end
	return current
end

local function SduiSearchAutocomplete(props, callback)
	local tokens = useTokens()
	local state, ref = React.useState(nil)
	local state2, ref2 = React.useState(nil)
	local state3, setState = React.useState(0)
	local ref3 = React.useRef(nil)
	local searchAutocompleteConfigKey = getSearchAutocompleteConfigKey(props.prefix)
	local uiStatus = useUiStatus(searchAutocompleteConfigKey)

	local callback2 = React.useCallback(function(p)
		local data, v = getSduiApiStore().getData(searchAutocompleteConfigKey)
		data.data(p)
		data.status(p)
		return v
	end, { searchAutocompleteConfigKey })

	SignalsReact.useSignalState(callback2)
	local _, v = getSduiApiStore().getData(searchAutocompleteConfigKey)
	local ref4 = React.useRef("")
	ref4.current = getDisplayedPrefix(ref4.current, props.prefix, uiStatus, v) -- inferred equivalent call
	local current = ref4.current

	React.useEffect(function()
		if state == nil then
			return
		end

		local connections = {}
		local lastTopmostFocusableDescendant
		local nextSelectionUp
		local flag = false
		local flag2 = false

		local function unlinkRow() -- 2 equivalent calls inferred from this helper
			if lastTopmostFocusableDescendant then
				lastTopmostFocusableDescendant.NextSelectionUp = nextSelectionUp
				lastTopmostFocusableDescendant = nil
				nextSelectionUp = nil
			end
		end
		local function updateFocusable()
			flag = false
			local topmostFocusableDescendant = getTopmostFocusableDescendant(state)
			if lastTopmostFocusableDescendant ~= topmostFocusableDescendant then
				unlinkRow() -- inferred equivalent call
				if topmostFocusableDescendant then
					lastTopmostFocusableDescendant = topmostFocusableDescendant
					nextSelectionUp = topmostFocusableDescendant.NextSelectionUp
				end
			end
			if topmostFocusableDescendant then
				if props.nextSelectionUp then
					topmostFocusableDescendant.NextSelectionUp = props.nextSelectionUp.current
				else
					topmostFocusableDescendant.NextSelectionUp = nil
				end
			end
			ref3.current = topmostFocusableDescendant
			if typeof(callback) == "function" then
				callback(topmostFocusableDescendant)
			elseif typeof(callback) == "table" then
				callback.current = topmostFocusableDescendant
			end
		end
		local function requestUpdate() -- 2 equivalent calls inferred from this helper
			if flag then
				return
			end
			flag = true
			task.defer(function()
				if not flag2 and flag then
					updateFocusable()
				end
			end)
		end
		local function trackRow(guiObject)
			if not guiObject:IsA("GuiObject") or connections[guiObject] then
				return
			end
			connections[guiObject] = {
				guiObject.AncestryChanged:Connect(requestUpdate),
				guiObject:GetPropertyChangedSignal("Selectable"):Connect(requestUpdate),
				guiObject:GetPropertyChangedSignal("Visible"):Connect(requestUpdate),
				guiObject:GetPropertyChangedSignal("AbsolutePosition"):Connect(requestUpdate),
			}
		end
		local function untrackRow(key) -- 2 equivalent calls inferred from this helper
			local connection = connections[key]
			if connection then
				for _, connection2 in connection do
					connection2:Disconnect()
				end
				connections[key] = nil
			end
		end
		local function updateContentHeight() -- 1 equivalent call inferred from this helper
			setState(state.AbsoluteSize.Y)
		end
		for _, descendant in state:GetDescendants() do
			trackRow(descendant)
		end
		updateFocusable()
		updateContentHeight() -- inferred equivalent call
		local descendantAddedConnection = state.DescendantAdded:Connect(function(descendant)
			trackRow(descendant)
			requestUpdate() -- inferred equivalent call
		end)
		local descendantRemovingConnection = state.DescendantRemoving:Connect(function(descendant)
			untrackRow(descendant) -- inferred equivalent call
			requestUpdate() -- inferred equivalent call
		end)
		local absoluteSizeChangedConnection = state:GetPropertyChangedSignal("AbsoluteSize")
			:Connect(updateContentHeight)
		return function()
			flag2 = true
			descendantAddedConnection:Disconnect()
			descendantRemovingConnection:Disconnect()
			absoluteSizeChangedConnection:Disconnect()
			for k in connections do
				untrackRow(k) -- inferred equivalent call
			end
			unlinkRow() -- inferred equivalent call

			ref3.current = nil
			if typeof(callback) == "function" then
				callback(nil)
			elseif typeof(callback) == "table" then
				callback.current = nil
			end
		end
	end, { state, callback, props.nextSelectionUp })

	React.useEffect(function()
		if state2 == nil or props.onAbsoluteSizeChange == nil then
			return
		end
		local function reportSize() -- 1 equivalent call inferred from this helper
			props.onAbsoluteSizeChange(state2)
		end
		reportSize() -- inferred equivalent call
		local absoluteSizeChangedConnection = state2:GetPropertyChangedSignal("AbsoluteSize"):Connect(reportSize)
		return function()
			absoluteSizeChangedConnection:Disconnect()
		end
	end, { state2, props.onAbsoluteSizeChange })

	if props.prefix == "" then
		return nil
	end

	local xSmall = if state3 > 0 then tokens.Padding.XSmall else 0
	local yOffset = state3 + xSmall
	local yOffset2 = math.max(0, math.min(yOffset, props.maxHeight or yOffset))
	return React.createElement(RoactGamepad.Focusable.Frame, {
		LayoutOrder = props.LayoutOrder,
		Size = if props.Size
			then UDim2.new(props.Size.X.Scale, props.Size.X.Offset, 0, yOffset2)
			else UDim2.new(1, 0, 0, yOffset2),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		SelectionGroup = true,
		SelectionBehaviorDown = Enum.SelectionBehavior.Stop,
		defaultChild = ref3,
		inputBindings = if props.onCancel
			then { CancelSearch = RoactGamepad.Input.onBegin(Enum.KeyCode.ButtonB, props.onCancel) }
			else nil,

		ref = ref2,
	}, {
		Scroll = React.createElement("ScrollingFrame", {
			Size = UDim2.fromScale(1, 1),
			CanvasSize = UDim2.fromOffset(0, yOffset),
			ScrollBarThickness = 0,
			ScrollingDirection = Enum.ScrollingDirection.Y,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Selectable = false,
			ClipsDescendants = true,
		}, {
			Content = React.createElement(SduiFeatureEntryPoint, {
				appPage = SearchAutocompleteSurface,
				configKey = getSearchAutocompleteConfigKey(current),
				shouldDisplayLoading = false,
				shouldDisplayError = false,
				Position = UDim2.fromOffset(0, xSmall),
				Size = UDim2.new(1, 0, 0, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
				additionalAnalyticsData = { prefix = current },
				ref = ref,
			}),
		}),
	})
end

return React.memo(React.forwardRef(SduiSearchAutocomplete))