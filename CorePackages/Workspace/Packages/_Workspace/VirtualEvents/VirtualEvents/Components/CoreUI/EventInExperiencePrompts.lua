local GuiService = game:GetService("GuiService")

local Package = script.Parent.Parent.Parent
local parent = Package.Parent

local React = require(parent.React)
local Cryo = require(parent.Cryo)

local useState = React.useState

local PromptConnections = require(Package.Components.CoreUI.PromptConnections)
local RsvpPrompt = require(Package.Components.CoreUI.RsvpPrompt)
local InGameRsvpPushUpsellTypes = require(Package.Common.InGameRsvpPushUpsellTypes)

local FocusNavigationUtils = require(parent.FocusNavigationUtils)
local FocusRoot = FocusNavigationUtils.FocusRoot
local FocusNavigableSurfaceIdentifierEnum = FocusNavigationUtils.FocusNavigableSurfaceIdentifierEnum

local defineFastFlag = game:DefineFastFlag("FixFocusWhenInGameMenuIsOpen", false)
local FFlagInGameRsvpPushUpsellEnabled = require(parent.SharedFlags).FFlagInGameRsvpPushUpsellEnabled
local FIntInGameRsvpPushUpsellDelayMs = require(Package.Flags.FIntInGameRsvpPushUpsellDelayMs)

local fetchInGameRsvpPushUpsell =
	if FFlagInGameRsvpPushUpsellEnabled then require(Package.Common.fetchInGameRsvpPushUpsell) else nil

local isInGameMenuOpen = if FFlagInGameRsvpPushUpsellEnabled then require(Package.Common.isInGameMenuOpen) else nil

local PushUpsellPromptContainer
if FFlagInGameRsvpPushUpsellEnabled then
	PushUpsellPromptContainer = require(Package.Components.CoreUI.PushUpsellPrompt.PushUpsellPromptContainer)
end

local _ = {
	PromptRsvp = "PromptRsvp",
	PromptPushUpsell = "PromptPushUpsell",
}

local v = { PromptRsvp = RsvpPrompt }
if FFlagInGameRsvpPushUpsellEnabled then
	v.PromptPushUpsell = PushUpsellPromptContainer
end

local function enqueuePrompt(player, p)
	if player.promptType ~= nil then
		return Cryo.Dictionary.join(player, {
			promptQueue = Cryo.List.join(player.promptQueue, { p }),
		})
	end
	return {
		promptType = p.promptType,
		promptData = p.promptData,
		promptQueue = {},
	}
end

local function dequeuePrompt(player)
	if not Cryo.isEmpty(player.promptQueue) then
		return Cryo.Dictionary.join(player, {
			promptType = player.promptQueue[1].promptType,
			promptData = player.promptQueue[1].promptData,
			promptQueue = Cryo.List.removeIndex(player.promptQueue, 1),
		})
	end
	return {
		promptType = nil,
		promptData = {},
		promptQueue = {},
	}
end

local function usePushUpsellPromptQueue(callback)
	local ref = React.useRef(true)
	React.useEffect(function()
		ref.current = true
		return function()
			ref.current = false
		end
	end, {})

	local ref2 = React.useRef(false)

	local callback2 = React.useCallback(function(promptData)
		if ref2.current then
			return
		end
		ref2.current = true
		callback(function(p)
			return enqueuePrompt(p, {
				promptType = "PromptPushUpsell",
				promptData = promptData,
			})
		end)
	end, { callback })

	return React.useCallback(function(eventId: string)
		fetchInGameRsvpPushUpsell.fetch():andThen(function(data)
			if data == nil then
				return
			end
			task.delay(FIntInGameRsvpPushUpsellDelayMs / 1000, function()
				if not ref.current or isInGameMenuOpen() then
					return
				end
				callback2({
					promptType = data.promptType,
					path = data.path,
					translations = data.translations,
					eventId = eventId,
				})
			end)
		end)
	end, { callback2 })
end

local function usePushUpsellPromptQueueDisabled(_)
	return nil
end

local fn = if FFlagInGameRsvpPushUpsellEnabled then usePushUpsellPromptQueue else usePushUpsellPromptQueueDisabled

local function EventInExperiencePrompts(p)
	local state, setState = useState({
		promptType = nil,
		promptData = nil,
		promptQueue = {},
	})

	local promptData = state.promptData
	local promptType = state.promptType

	local closePrompt = React.useCallback(function()
		if FFlagInGameRsvpPushUpsellEnabled then
			setState(dequeuePrompt)
			return
		end
		if Cryo.isEmpty(state.promptQueue) then
			setState({
				promptType = nil,
				promptData = {},
				promptQueue = {},
			})
		else
			setState(Cryo.Dictionary.join(state, {
				promptType = state.promptQueue[1].promptType,
				promptData = state.promptQueue[1].promptData,
				promptQueue = Cryo.List.removeIndex(state.promptQueue, 1),
			}))
		end
	end, { state, setState })

	local onRsvpGoingSucceeded = fn(setState)

	local prompt
	if promptType then
		local entry = v[promptType]
		if entry then
			prompt = React.createElement(entry, {
				enableInputDelayed = p.enableInputDelayed,
				promptData = promptData,
				closePrompt = closePrompt,
				overrideUseWideMode = p.overrideUseWideMode,
				onRsvpGoingSucceeded = onRsvpGoingSucceeded,
			})
		else
			error(`Unexpected prompt type: {promptType}!`)
		end
	end

	local openRsvpPrompt = React.useCallback(function(eventId: string, eventDetails)
		if FFlagInGameRsvpPushUpsellEnabled then
			setState(function(p)
				return enqueuePrompt(p, {
					promptType = "PromptRsvp",
					promptData = {
						eventId = eventId,
						eventDetails = eventDetails,
					},
				})
			end)
			return
		end
		if state.promptType ~= nil then
			setState(Cryo.Dictionary.join(state, {
				promptQueue = Cryo.List.join(state.promptQueue, {
					{
						promptType = "PromptRsvp",
						promptData = {
							eventId = eventId,
							eventDetails = eventDetails,
						},
					},
				}),
			}))
		else
			setState({
				promptType = "PromptRsvp",
				promptData = {
					eventId = eventId,
					eventDetails = eventDetails,
				},
				promptQueue = {},
			})
		end
	end, { state, setState })

	local state2

	if defineFastFlag then
		local setState2
		state2, setState2 = React.useState(GuiService.MenuIsOpen)

		React.useEffect(function()
			if not prompt then
				return
			end

			setState2(GuiService.MenuIsOpen)

			local menuOpenedConnection = GuiService.MenuOpened:Connect(function()
				setState2(true)
			end)
			local menuClosedConnection = GuiService.MenuClosed:Connect(function()
				setState2(false)
			end)
			return function()
				menuOpenedConnection:Disconnect()
				menuClosedConnection:Disconnect()
			end
		end, { prompt })
	end

	return React.createElement(React.Fragment, {}, {
		PromptConnections = React.createElement(PromptConnections, {
			openRsvpPrompt = openRsvpPrompt,
			closePrompt = closePrompt,
		}),

		FocusNavigationCoreScriptsWrapper = if prompt
			then React.createElement(FocusRoot, {
				surfaceIdentifier = FocusNavigableSurfaceIdentifierEnum.CentralOverlay,
				isIsolated = true,
				isAutoFocusRoot = true,
				isFocusable = if defineFastFlag then not state2 else nil,
			}, { Prompt = prompt })
			else nil,
	})
end

return EventInExperiencePrompts