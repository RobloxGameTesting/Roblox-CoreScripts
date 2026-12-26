local StreamNotifications = script:FindFirstAncestor("StreamNotifications")
local parent = StreamNotifications.Parent

local React = require(parent.React)
local SignalsReact = require(parent.SignalsReact)
local SduiSharedUtilities = require(parent.SduiSharedUtilities)

local ContentPageConstants = require(StreamNotifications.ContentPage.ContentPageConstants)

local SduiFeatureEntryPoint = SduiSharedUtilities.SduiFeatureEntryPoint
local getSduiApiStore = SduiSharedUtilities.getSduiApiStore
local usePageScopeRef = SduiSharedUtilities.usePageScopeRef

local ConfigKey = ContentPageConstants.ConfigKey

local function StreamNotificationsContentPage(props)
	usePageScopeRef(ConfigKey)
	local signalState = SignalsReact.useSignalState(getSduiApiStore().getData(ConfigKey).data)

	local states = {}
	if signalState then
		for _, state in signalState do
			if
				state.identifier
				and state.identifier ~= ""
				and state.identifier ~= ContentPageConstants.FeedEntryIdentifier
				and state.config
			then
				table.insert(states, state)
			end
		end
	end
	table.sort(states, function(a, b)
		return a.identifier < b.identifier
	end)

	local children = {}
	for layoutOrder, state in states do
		children[state.identifier] = React.createElement(SduiFeatureEntryPoint, {
			configKey = ConfigKey,
			identifier = state.identifier,
			appPage = ConfigKey,
			shouldDisplayLoading = false,
			shouldDisplayError = false,
			LayoutOrder = layoutOrder,
		})
	end
	if not (#states > 0) then
		return nil
	end

	children.UIListLayout = React.createElement("UIListLayout", {
		FillDirection = Enum.FillDirection.Vertical,
		SortOrder = Enum.SortOrder.LayoutOrder,
	})

	return React.createElement("Frame", {
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		LayoutOrder = props.LayoutOrder,
		Position = props.Position,
	}, children)
end

return StreamNotificationsContentPage