local PurchasePrompt = script:FindFirstAncestor("PurchasePrompt")
local parent = PurchasePrompt.Parent
local ContextActionService = game:GetService("ContextActionService")

local React = require(parent.React)
local useLocalization = require(parent.Localization).Hooks.useLocalization

local VIPServerJoinView = require(script.Parent.VIPServerJoinView)
local types = require(PurchasePrompt.types)

local options = { event_type = "show", component = "join_private_server_modal" }

local options2 = { event_type = "click", component = "private_server_config", subcomponent = "join_now_btn" }

local options3 = {
	event_type = "click",
	component = "private_server_config",
	subcomponent = "not_now_btn",
}

local function useVIPServerJoinViewModel(data)
	local locales = useLocalization({
		title = "Feature.PrivateServers.Label.YourPrivateServerIsReadyToJoin",
		join = "Common.VisitGame.Label.Play",
		somethingWentWrong = "CommonUI.Messages.Response.SomethingWentWrong",
	})

	local isJoining, setIsJoining = React.useState(false)
	local hasError, setHasError = React.useState(false)

	local ref = React.useRef(false)
	local ref2 = React.useRef(nil)

	React.useEffect(function()
		data.logEvent(options)
	end, {})

	React.useEffect(function()
		return function()
			if ref2.current then
				ref2.current()
			end
		end
	end, {})

	local onJoin = React.useCallback(function()
		if ref.current then
			return
		end
		ref.current = true
		setIsJoining(true)
		setHasError(false)
		data.logEvent(options2)

		ref2.current = data.teleport(data.vipServerAccessCode, function()
			ref.current = false
			setIsJoining(false)
			setHasError(true)
		end)
	end, { data.teleport, data.vipServerAccessCode, data.logEvent })

	local callback = React.useCallback(function()
		data.logEvent(options3)
		data.onClose()
	end, { data.onClose, data.logEvent })

	local ref3 = React.useRef(callback)
	ref3.current = callback

	React.useEffect(function()
		ContextActionService:BindCoreAction(
			"VIPServerJoinCloseButtonBind",
			function(_, userInputState)
				if userInputState == Enum.UserInputState.Begin then
					ref3.current()
				end
			end,
			false,
			Enum.KeyCode.ButtonB
		)
		return function()
			ContextActionService:UnbindCoreAction("VIPServerJoinCloseButtonBind")
		end
	end, {})

	return {
		locales = locales,
		serverName = data.serverName,
		gameName = data.gameName,
		thumbnailUrl = data.thumbnailUrl,
		hasError = hasError,
		isJoining = isJoining,
		onJoin = onJoin,
		onClose = callback,
		focusRootRef = data.focusRootRef,
		joinButtonRef = data.joinButtonRef,
	}
end

return useVIPServerJoinViewModel