local ChatUIPrimitives = script:FindFirstAncestor("ChatUIPrimitives")
local parent = ChatUIPrimitives.Parent
local React = require(parent.React)
local Foundation = require(parent.Foundation)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)
local useInExperienceLocalization = require(ChatUIPrimitives.Hooks.useInExperienceLocalization)
local useRobloxLocale = require(ChatUIPrimitives.Hooks.useRobloxLocale)
local formatTimestamp = require(script.Parent.Parent.MessageList.formatTimestamp)
local getRelativeTimestampLabel = require(script.Parent.getRelativeTimestampLabel)
local MessageClockContext = require(script.Parent.MessageClockContext)
local useMessageClock = require(script.Parent.useMessageClock)
local TimestampFormatContext = require(script.Parent.TimestampFormatContext)

local function MessageTimestamp(props)
	local inExperienceLocalization = useInExperienceLocalization()
	local robloxLocale = useRobloxLocale()
	local messageClock = React.useContext(MessageClockContext)
	local messageClock2 = useMessageClock({ enabled = messageClock == nil })
	local messageClock3 = if messageClock ~= nil then messageClock else messageClock2

	local getSentAtUnixMilliseconds = props.getSentAtUnixMilliseconds
	local isAbsolute = React.useContext(TimestampFormatContext) == "absolute"

	local computed = React.useMemo(function()
		local function formatAbsolute(sentAtUnixMilliseconds: number, p: number)
			return formatTimestamp(sentAtUnixMilliseconds, p, robloxLocale)
		end
		return Signals.createComputed(function(p)
			local sentAtUnixMilliseconds = getSentAtUnixMilliseconds(p)
			local result = messageClock3(p)
			if isAbsolute then
				return formatAbsolute(sentAtUnixMilliseconds, result)
			end
			return getRelativeTimestampLabel(sentAtUnixMilliseconds, result, inExperienceLocalization, formatAbsolute)
		end)
	end, { getSentAtUnixMilliseconds, messageClock3, inExperienceLocalization, robloxLocale, isAbsolute })
	local text = SignalsReact.useSignalBinding(computed)

	local tag = Foundation.Hooks.useDefaultTags(props.tag, "auto-xy")
	return React.createElement(Foundation.Text, {
		tag = tag,
		Text = text,
		LayoutOrder = props.LayoutOrder,
		testId = props.testId,
	})
end

return React.memo(MessageTimestamp)