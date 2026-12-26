local Package = script.Parent.Parent.Parent
local parent = Package.Parent

local useRoactService = require(parent.RobloxAppHooks).useRoactService
local RoactNetworking = require(parent.RoactServiceTags).RoactNetworking

local React = require(parent.React)
local ReactUtils = require(parent.ReactUtils)

local useContext = React.useContext
local useEventConnection = ReactUtils.useEventConnection

local fetchEventDetails = require(Package.Common.fetchEventDetails)

local ServiceOverrideContext = require(Package.Components.CoreUI.ServiceOverrideContext)

local FFlagInGameRsvpPushUpsellEnabled = require(parent.SharedFlags).FFlagInGameRsvpPushUpsellEnabled

local function PromptConnections(player)
	local roactService = useRoactService(RoactNetworking)

	local serviceOverride = useContext(ServiceOverrideContext)

	local socialService = serviceOverride.socialService

	local callback = React.useCallback(function(p: string)
		fetchEventDetails(roactService, p):andThen(function(p2)
			player.openRsvpPrompt(p, p2)
		end, function(err)
			socialService:PromptRsvpToEventCompleted(p, false, Enum.RsvpStatus.None)
			warn("Error fetching event details: ", err)

			if not FFlagInGameRsvpPushUpsellEnabled then
				player.closePrompt()
			end
		end)
	end, { player.openRsvpPrompt, roactService })

	useEventConnection(socialService.ShowPromptRsvpToEvent, callback)

	return React.createElement(React.Fragment, {}, {})
end

return PromptConnections