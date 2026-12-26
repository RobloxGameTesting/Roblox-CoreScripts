local ChatUIPrimitives = script:FindFirstAncestor("ChatUIPrimitives")
local parent = ChatUIPrimitives.Parent

local RunService = game:GetService("RunService")

local Foundation = require(parent.Foundation)
local React = require(parent.React)
local useEventConnection = require(parent.ReactUtils).useEventConnection
local useRobloxLocale = require(ChatUIPrimitives.Hooks.useRobloxLocale)

local function formatRemaining(untilTimestamp: number, robloxLocale: string) -- 1 equivalent call inferred from this helper
	local timeLeft = math.max(math.floor(untilTimestamp - DateTime.now().UnixTimestamp), 0)
	local text = timeLeft >= 3600 and "HH:mm:ss" or "m:ss"
	return DateTime.fromUnixTimestamp(timeLeft):FormatUniversalTime(text, robloxLocale)
end

local function Countdown(props)
	local robloxLocale = useRobloxLocale()
	local untilTimestamp = props.untilTimestamp
	local testHeartbeat = props.testHeartbeat or RunService.Heartbeat
	local text, setText = React.useBinding(formatRemaining(untilTimestamp, robloxLocale))

	local callback = React.useCallback(function()
		local formattedRemaining = formatRemaining(untilTimestamp, robloxLocale) -- inferred equivalent call
		if formattedRemaining ~= text:getValue() then
			setText(formattedRemaining)
		end
	end, { untilTimestamp, robloxLocale, text, setText })
	useEventConnection(testHeartbeat, callback)

	return React.createElement(Foundation.Text, {
		tag = "auto-xy text-title-medium text-no-wrap content-default",
		Text = text,
		testId = "countdown",
		LayoutOrder = props.LayoutOrder,
	})
end

return Countdown