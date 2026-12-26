local ChatUIPrimitives = script:FindFirstAncestor("ChatUIPrimitives")
local parent = ChatUIPrimitives.Parent
local React = require(parent.React)
local Foundation = require(parent.Foundation)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)
local useRobloxLocale = require(ChatUIPrimitives.Hooks.useRobloxLocale)
local groupMessages = require(script.Parent.groupMessages)
local formatTimestamp = require(script.Parent.formatTimestamp)
local Sizing = require(script.Parent.Parent.Sizing)
local FFlagExpChatLocalizeMessageTimestamp = require(ChatUIPrimitives.Flags.FFlagExpChatLocalizeMessageTimestamp)

local function TimestampText(props)
	local sizing = Sizing.useSizing()
	local tag = Foundation.Hooks.useDefaultTags(sizing.timestamp.tag, "size-full-0 auto-y text-align-x-center")
	return React.createElement(Foundation.Text, {
		tag = tag,
		Text = props.label,
	})
end

local function TimestampItemLocalized(props)
	local robloxLocale = useRobloxLocale()
	local itemSignal = props.itemSignal
	local computed = React.useMemo(function()
		return Signals.createComputed(function(p)
			local itemSignal2 = itemSignal(p)
			return formatTimestamp(
				itemSignal2.displayUnixMilliseconds,
				itemSignal2.referenceUnixMilliseconds,
				robloxLocale
			)
		end)
	end, { itemSignal, robloxLocale })
	local label = SignalsReact.useSignalBinding(computed)
	return React.createElement(TimestampText, { label = label })
end

local function TimestampItemDefault(props)
	local label = SignalsReact.useSignalBinding(function(p)
		local itemSignal = props.itemSignal(p)
		return formatTimestamp(itemSignal.displayUnixMilliseconds, itemSignal.referenceUnixMilliseconds)
	end)
	return React.createElement(TimestampText, { label = label })
end

return if FFlagExpChatLocalizeMessageTimestamp then TimestampItemLocalized else TimestampItemDefault