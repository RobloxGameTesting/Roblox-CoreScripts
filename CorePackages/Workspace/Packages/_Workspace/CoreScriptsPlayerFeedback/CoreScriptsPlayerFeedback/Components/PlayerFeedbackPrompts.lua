local CoreScriptsPlayerFeedback = script:FindFirstAncestor("CoreScriptsPlayerFeedback")
local parent = CoreScriptsPlayerFeedback.Parent

local React = require(parent.React)
local Cryo = require(parent.Cryo)
local FocusNavigationUtils = require(parent.FocusNavigationUtils)

local FocusRoot = FocusNavigationUtils.FocusRoot
local FocusNavigableSurfaceIdentifierEnum = FocusNavigationUtils.FocusNavigableSurfaceIdentifierEnum

local PromptConnections = require(script.Parent.PromptConnections)
local PlayerFeedbackPrompt = require(CoreScriptsPlayerFeedback.Components.PlayerFeedbackPrompt)
local PlayerSupportPrompt = require(CoreScriptsPlayerFeedback.Components.PlayerSupportPrompt)
local UnavailablePrompt = require(CoreScriptsPlayerFeedback.Components.UnavailablePrompt)
local PlayerSupportUnavailablePrompt = require(CoreScriptsPlayerFeedback.Components.PlayerSupportUnavailablePrompt)
local PlayerSupportToast = require(CoreScriptsPlayerFeedback.Components.PlayerSupportToast)
local GetFFlagEnablePlayerSupportPrompt = require(CoreScriptsPlayerFeedback.Flags.GetFFlagEnablePlayerSupportPrompt)
local FFlagPlayerSupportPromptEventIngest = require(CoreScriptsPlayerFeedback.Flags.FFlagPlayerSupportPromptEventIngest)
local FFlagPlayerSupportAlwaysShareUserId = require(CoreScriptsPlayerFeedback.Flags.FFlagPlayerSupportAlwaysShareUserId)
local FFlagPlayerSupportAllowCreatorReply = require(CoreScriptsPlayerFeedback.Flags.FFlagPlayerSupportAllowCreatorReply)
local PlayerSupportPromptTelemetry = require(CoreScriptsPlayerFeedback.Telemetry.PlayerSupportPromptTelemetry)
local constants = require(CoreScriptsPlayerFeedback.constants)

local Localization = require(parent.Localization)
local useLocalization = Localization.Hooks.useLocalization
local fFlagEnablePlayerSupportPrompt = GetFFlagEnablePlayerSupportPrompt()

local keys = {
	TICKET_CREATION_SUBMITTED = "ToastSubmitted",
	TICKET_CREATION_FAILED = "ToastFailed",
}

local reasonSet = {
	TICKET_CREATION_TEXT_FILTER_ERROR = true,
	TICKET_CREATION_GIBBERISH_ERROR = true,
}

local _ = {
	PromptFeedback = "PromptFeedback",
	PromptPlayerSupport = "PromptPlayerSupport",
	PromptUnavailable = "PromptUnavailable",
	PromptPlayerSupportUnavailable = "PromptPlayerSupportUnavailable",
}

local options = {
	UserIdAlwaysShared = false,
	RepliesTurnedOffBySystem = false,
}

local v = FFlagPlayerSupportAlwaysShareUserId or FFlagPlayerSupportAllowCreatorReply

local function toSupportPromptOptions(player) -- 1 equivalent call inferred from this helper
	if type(player) ~= "table" then
		return nil
	end

	return {
		UserIdAlwaysShared = player.UserIdAlwaysShared == true,
		RepliesTurnedOffBySystem = player.RepliesTurnedOffBySystem == true,
	}
end

local memo = React.memo(function(p)
	local state, setState = React.useState({
		promptType = nil,
		promptData = nil,
		promptQueue = {},
	})

	local promptData = state.promptData
	local promptType = state.promptType

	local closePrompt = React.useCallback(function()
		setState(function(p)
			local promptQueue = p.promptQueue or {}
			if not Cryo.isEmpty(promptQueue) then
				local prompt = promptQueue[1]
				return {
					promptType = prompt.promptType,
					promptData = prompt.promptData,
					promptQueue = Cryo.List.removeIndex(promptQueue, 1),
				}
			end
			return {
				promptType = nil,
				promptData = {},
				promptQueue = {},
			}
		end)
	end, {})

	local openFeedbackPrompt = React.useCallback(function()
		setState(function(data)
			if data.promptType ~= nil then
				local promptQueue = data.promptQueue or {}
				return {
					promptType = data.promptType,
					promptData = data.promptData,
					promptQueue = Cryo.List.join(promptQueue, {
						{
							promptType = "PromptFeedback",
							promptData = {},
						},
					}),
				}
			end
			return {
				promptType = "PromptFeedback",
				promptData = {},
				promptQueue = {},
			}
		end)
	end, {})

	local openUnavailablePrompt = React.useCallback(function(reason: string)
		setState(function(data)
			if data.promptType ~= nil then
				local promptQueue = data.promptQueue or {}
				return {
					promptType = data.promptType,
					promptData = data.promptData,
					promptQueue = Cryo.List.join(promptQueue, {
						{
							promptType = "PromptUnavailable",
							promptData = { reason = reason },
						},
					}),
				}
			end
			return {
				promptType = "PromptUnavailable",
				promptData = { reason = reason },
				promptQueue = {},
			}
		end)
	end, {})

	local prompt
	if promptType then
		if promptType == "PromptUnavailable" then
			prompt = React.createElement(UnavailablePrompt, {
				enableInputDelayed = p.enableInputDelayed,
				reason = if promptData then promptData.reason else nil,
				closePrompt = closePrompt,
			})
		elseif promptType == "PromptFeedback" then
			prompt = React.createElement(PlayerFeedbackPrompt, {
				enableInputDelayed = p.enableInputDelayed,
				promptData = promptData,
				closePrompt = closePrompt,
			})
		else
			error(string.format("Unexpected prompt type: %s!", tostring(promptType)))
		end
	end

	return React.createElement(React.Fragment, {}, {
		PromptConnections = React.createElement(PromptConnections, {
			openFeedbackPrompt = openFeedbackPrompt,
			openPlayerSupportPrompt = nil,
			openUnavailablePrompt = openUnavailablePrompt,
			openPlayerSupportUnavailablePrompt = nil,
			closePrompt = closePrompt,
		}),

		FocusNavigationCoreScriptsWrapper = prompt and React.createElement(FocusRoot, {
			surfaceIdentifier = FocusNavigableSurfaceIdentifierEnum.CentralOverlay,
			isIsolated = true,
			isAutoFocusRoot = true,
		}, { Prompt = prompt }),
	})
end)

local memo2 = React.memo(function(p)
	local localization = useLocalization({
		ToastSubmitted = "CoreScripts.FeedbackPrompt.PlayerSupportPrompt.Toast.Submitted",
		ToastFailed = "CoreScripts.FeedbackPrompt.PlayerSupportPrompt.Toast.Failed",
	})

	local state, setState = React.useState({
		promptType = nil,
		promptData = nil,
		promptQueue = {},
	})
	local text, setText = React.useState(nil)
	local description, setDescription = React.useState("")
	local category, setCategory = React.useState("")
	local shareUserId, setShareUserId = React.useState(false)

	local state2, setState2
	if FFlagPlayerSupportAllowCreatorReply then
		state2, setState2 = React.useState(true)
	end

	local state3, setState3
	if v then
		state3, setState3 = React.useState(options)
	end
	local userIdAlwaysShared = FFlagPlayerSupportAlwaysShareUserId and state3.UserIdAlwaysShared

	local v2 = FFlagPlayerSupportAllowCreatorReply and not state3.RepliesTurnedOffBySystem

	local promptData = state.promptData
	local promptType = state.promptType

	local onFormAbandoned = React.useCallback(function()
		setDescription("")
		setCategory("")
		setShareUserId(false)
		if FFlagPlayerSupportAllowCreatorReply then
			setState2(true)
		end
	end, {})

	local onDismiss = React.useCallback(function()
		setText(nil)
	end, {})

	local closePrompt = React.useCallback(function()
		setState(function(p)
			local promptQueue = p.promptQueue or {}
			if not Cryo.isEmpty(promptQueue) then
				local prompt = promptQueue[1]
				return {
					promptType = prompt.promptType,
					promptData = prompt.promptData,
					promptQueue = Cryo.List.removeIndex(promptQueue, 1),
				}
			end
			return {
				promptType = nil,
				promptData = {},
				promptQueue = {},
			}
		end)
	end, {})

	local openFeedbackPrompt = React.useCallback(function()
		setState(function(data)
			if data.promptType ~= nil then
				local promptQueue = data.promptQueue or {}
				return {
					promptType = data.promptType,
					promptData = data.promptData,
					promptQueue = Cryo.List.join(promptQueue, {
						{
							promptType = "PromptFeedback",
							promptData = {},
						},
					}),
				}
			end
			return {
				promptType = "PromptFeedback",
				promptData = {},
				promptQueue = {},
			}
		end)
	end, {})

	local openPlayerSupportPrompt = React.useCallback(function(p)
		local supportPromptOptions = if v then toSupportPromptOptions(p) else nil -- inferred equivalent call
		if supportPromptOptions then
			setState3(supportPromptOptions)
		end
		setState(function(data)
			if data.promptType ~= nil then
				local promptQueue = data.promptQueue or {}
				return {
					promptType = data.promptType,
					promptData = data.promptData,
					promptQueue = Cryo.List.join(promptQueue, {
						{
							promptType = "PromptPlayerSupport",
							promptData = {},
						},
					}),
				}
			end
			return {
				promptType = "PromptPlayerSupport",
				promptData = {},
				promptQueue = {},
			}
		end)
	end, {})

	local openUnavailablePrompt = React.useCallback(function(reason: string)
		setState(function(data)
			if data.promptType ~= nil then
				local promptQueue = data.promptQueue or {}
				return {
					promptType = data.promptType,
					promptData = data.promptData,
					promptQueue = Cryo.List.join(promptQueue, {
						{
							promptType = "PromptUnavailable",
							promptData = { reason = reason },
						},
					}),
				}
			end
			return {
				promptType = "PromptUnavailable",
				promptData = { reason = reason },
				promptQueue = {},
			}
		end)
	end, {})

	local openPlayerSupportUnavailablePrompt = React.useCallback(
		function(reason: string)
			if FFlagPlayerSupportPromptEventIngest then
				PlayerSupportPromptTelemetry.logTicketResult(reason, {
					category = category,
					shareUserId = if userIdAlwaysShared
						then true
						else constants.PLAYER_SUPPORT_CATEGORIES_REQUIRING_USER_ID[category] == true or shareUserId,

					descriptionLength = #description,
				})
			end
			local key = keys[reason]
			if key then
				onFormAbandoned()
				setText(localization[key])
				return
			end
			setState(function(data)
				if data.promptType ~= nil then
					local promptQueue = data.promptQueue or {}
					return {
						promptType = data.promptType,
						promptData = data.promptData,
						promptQueue = Cryo.List.join(promptQueue, {
							{
								promptType = "PromptPlayerSupportUnavailable",
								promptData = { reason = reason },
							},
						}),
					}
				end
				return {
					promptType = "PromptPlayerSupportUnavailable",
					promptData = { reason = reason },
					promptQueue = {},
				}
			end)
		end,
		if FFlagPlayerSupportPromptEventIngest then {
			localization,
			onFormAbandoned,
			category,
			shareUserId,
			description,
			userIdAlwaysShared,
		} else { localization, onFormAbandoned }
	)

	local prompt
	if promptType then
		if promptType == "PromptUnavailable" then
			prompt = React.createElement(UnavailablePrompt, {
				enableInputDelayed = p.enableInputDelayed,
				reason = if promptData then promptData.reason else nil,
				closePrompt = closePrompt,
			})
		elseif promptType == "PromptPlayerSupportUnavailable" then
			local reason = if promptData then promptData.reason else nil
			prompt = React.createElement(PlayerSupportUnavailablePrompt, {
				enableInputDelayed = p.enableInputDelayed,
				reason = reason,
				closePrompt = closePrompt,
				openPlayerSupportPrompt = if reasonSet[reason] then openPlayerSupportPrompt else nil,
			})
		elseif promptType == "PromptPlayerSupport" then
			prompt = React.createElement(PlayerSupportPrompt, {
				enableInputDelayed = p.enableInputDelayed,
				promptData = promptData,
				closePrompt = closePrompt,
				description = description,
				setDescription = setDescription,
				category = category,
				setCategory = setCategory,
				shareUserId = shareUserId,
				setShareUserId = setShareUserId,
				userIdAlwaysShared = userIdAlwaysShared,
				allowCreatorReply = if v2 then state2 else nil,
				setAllowCreatorReply = if v2 then setState2 else nil,
				onFormAbandoned = onFormAbandoned,
			})
		elseif promptType == "PromptFeedback" then
			prompt = React.createElement(PlayerFeedbackPrompt, {
				enableInputDelayed = p.enableInputDelayed,
				promptData = promptData,
				closePrompt = closePrompt,
			})
		else
			error(string.format("Unexpected prompt type: %s!", tostring(promptType)))
		end
	end

	return React.createElement(React.Fragment, {}, {
		PromptConnections = React.createElement(PromptConnections, {
			openFeedbackPrompt = openFeedbackPrompt,
			openPlayerSupportPrompt = openPlayerSupportPrompt,
			openUnavailablePrompt = openUnavailablePrompt,
			openPlayerSupportUnavailablePrompt = openPlayerSupportUnavailablePrompt,
			closePrompt = closePrompt,
		}),

		FocusNavigationCoreScriptsWrapper = prompt and React.createElement(FocusRoot, {
			surfaceIdentifier = FocusNavigableSurfaceIdentifierEnum.CentralOverlay,
			isIsolated = true,
			isAutoFocusRoot = true,
		}, { Prompt = prompt }),

		Toast = if text
			then React.createElement(PlayerSupportToast, {
				text = text,
				onDismiss = onDismiss,
			})
			else nil,
	})
end)

local memo3 = React.memo(function(props)
	if fFlagEnablePlayerSupportPrompt then
		return React.createElement(memo2, props)
	end

	return React.createElement(memo, props)
end)

return memo3