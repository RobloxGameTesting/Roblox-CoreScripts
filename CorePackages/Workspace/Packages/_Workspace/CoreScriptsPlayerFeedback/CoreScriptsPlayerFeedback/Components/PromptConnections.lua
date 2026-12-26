local CoreScriptsPlayerFeedback = script:FindFirstAncestor("CoreScriptsPlayerFeedback")
local parent = CoreScriptsPlayerFeedback.Parent
local ReactUtils = require(parent.ReactUtils)
local GetFFlagEnablePlayerSupportPrompt = require(CoreScriptsPlayerFeedback.Flags.GetFFlagEnablePlayerSupportPrompt)

local React = require(parent.React)
local useEventConnection = ReactUtils.useEventConnection

local fFlagEnablePlayerSupportPrompt = GetFFlagEnablePlayerSupportPrompt()

local memo = React.memo(function(p)
	useEventConnection(p.event, p.handler)
	return nil
end)

local memo2 = React.memo(function(props)
	local SocialService = game:GetService("SocialService")

	local callback = React.useCallback(function()
		props.openFeedbackPrompt()
	end, { props.openFeedbackPrompt })
	local callback2 = React.useCallback(
		function(feedbackType, p)
			local isPlayerSupport = false
			pcall(function()
				isPlayerSupport = feedbackType == Enum.FeedbackType.PlayerSupport
			end)
			if isPlayerSupport then
				if props.openPlayerSupportPrompt then
					props.openPlayerSupportPrompt(p)
				else
					props.openFeedbackPrompt()
				end
			else
				props.openFeedbackPrompt()
			end
		end,
		{ props.openFeedbackPrompt, props.openPlayerSupportPrompt }
	)

	local handler = if fFlagEnablePlayerSupportPrompt then callback2 else callback

	local callback3 = React.useCallback(function(p: string)
		if props.openUnavailablePrompt then
			props.openUnavailablePrompt(p)
		end
	end, { props.openUnavailablePrompt })
	local callback4 = React.useCallback(function(p: string, feedbackType)
		local isPlayerSupport = false
		pcall(function()
			isPlayerSupport = feedbackType == Enum.FeedbackType.PlayerSupport
		end)
		if isPlayerSupport then
			if props.openPlayerSupportUnavailablePrompt then
				props.openPlayerSupportUnavailablePrompt(p)
			end
		elseif props.openUnavailablePrompt then
			props.openUnavailablePrompt(p)
		end
	end, { props.openUnavailablePrompt, props.openPlayerSupportUnavailablePrompt })

	local handler2 = if fFlagEnablePlayerSupportPrompt then callback4 else callback3
	local event
	local event2

	if SocialService then
		local success, result = pcall(function()
			return SocialService.ShowPromptFeedbackSubmission
		end)
		if success then
			event = result
		end

		local success2, result2 = pcall(function()
			return SocialService.ShowPromptFeedbackUnavailable
		end)
		if success2 then
			event2 = result2
		end
	end

	return React.createElement(React.Fragment, {}, {
		Show = event and React.createElement(memo, {
			event = event,
			handler = handler,
		}) or nil,
		Unavailable = event2 and React.createElement(memo, {
			event = event2,
			handler = handler2,
		}) or nil,
	})
end)

return memo2