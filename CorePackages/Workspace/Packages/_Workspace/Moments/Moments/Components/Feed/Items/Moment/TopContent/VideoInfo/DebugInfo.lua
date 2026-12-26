local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)
local SignalsReact = require(parent.SignalsReact)

local MomentContext = require(script.Parent.Parent.Parent.MomentContext)
local GetMomentsPreferencesStore = require(Moments.Stores.GetMomentsPreferencesStore)

local TextInput = Foundation.TextInput
local View = Foundation.View
local InputSize = Foundation.Enums.InputSize

local useSignalState = SignalsReact.useSignalState

local function noop() end

local function DebugInfo(props)
	local momentsPreferencesStore = GetMomentsPreferencesStore(false)
	local signalState = useSignalState(momentsPreferencesStore.getDebugModeEnabled)
	local moment = MomentContext.useMoment()

	if not signalState then
		return nil
	end

	local data = moment.store.getData(false)
	local feedItemId = data.feedItemId or ""

	return React.createElement(View, {
		LayoutOrder = props.LayoutOrder,
		tag = "col align-x-left gap-small size-full-0 auto-y",
	}, {
		DebugMomentId = React.createElement(TextInput, {
			label = "momentId",
			LayoutOrder = 1,
			onChanged = noop,
			size = InputSize.Medium,
			text = moment.momentId,
			width = UDim.new(1, 0),
		}),
		DebugFeedItemId = React.createElement(TextInput, {
			label = "feedItemId",
			LayoutOrder = 2,
			onChanged = noop,
			size = InputSize.Medium,
			text = feedItemId,
			width = UDim.new(1, 0),
		}),
	})
end

return React.memo(DebugInfo)