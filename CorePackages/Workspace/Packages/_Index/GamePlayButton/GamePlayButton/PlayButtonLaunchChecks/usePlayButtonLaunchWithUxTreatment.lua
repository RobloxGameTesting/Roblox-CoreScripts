local GamePlayButton = script:FindFirstAncestor("GamePlayButton")
local PlayButtonTypes = require(GamePlayButton.PlayButtonTypes)

local parent = GamePlayButton.Parent
local React = require(parent.React)
local useDispatch = require(parent.RoactUtils).Hooks.RoactRodux.useDispatch
local useRoactService = require(parent.RobloxAppHooks).useRoactService
local AppEventIngestService = require(parent.RoactServiceTags).AppEventIngestService
local unlockPlayIntent = require(parent.DiscoveryAnalytics).Events.unlockPlayIntent
local OpenPlayButtonUpsellDialog = require(parent.DiscoveryRouting).OpenPlayButtonUpsellDialog
local closeCentralOverlay = require(parent.CentralOverlay).Thunks.CloseCentralOverlay
local flaggedMutedError = require(parent.Loggers).flaggedMutedError
local DiscoveryTypes = require(parent.DiscoveryTypes)
local PlayableUxTreatmentEnum = DiscoveryTypes.PlayableUxTreatmentEnum
local PlayabilityStatusEnum = DiscoveryTypes.PlayabilityStatusEnum
local PlayabilityRodux = require(parent.PlayabilityRodux)
local FFlagLuaAppCloudClientPlayButtonOffer = require(parent.SharedFlags).FFlagLuaAppCloudClientPlayButtonOffer

local function asReconfirmLaunchModalData(data) -- 1 equivalent call inferred from this helper
	if not data then
		return nil
	end

	if
		type(data.titleText) ~= "string"
		or type(data.bodyText) ~= "string"
		or type(data.primaryActionText) ~= "string"
		or type(data.secondaryActionText) ~= "string"
	then
		return nil
	end

	return data
end

return function(p, universeId, callback, pageName: string?)
	local roactService = useRoactService(AppEventIngestService)
	local dispatch = useDispatch()

	local callback2 = React.useCallback(function(upsellName)
		unlockPlayIntent(roactService, {
			universeId = universeId,
			upsellName = upsellName,
			playabilityStatus = p and p.playabilityStatus or nil,
			pageName = pageName,
		})
	end, {
		roactService,
		universeId,
		p,
		pageName,
	})

	return React.useCallback(
		function(p2, p3: string?, p4)
			if
				not p
				or not p.playableUxTreatment
				or not p.playableUxTreatment.treatment
				or p.playabilityStatus ~= PlayabilityStatusEnum.Playable
			then
				if FFlagLuaAppCloudClientPlayButtonOffer and p4 ~= nil then
					callback(p2, p3, p4)
				else
					callback(p2, p3)
				end
				return
			end

			if p.playableUxTreatment.treatment == PlayableUxTreatmentEnum.ReconfirmLaunchModal then
				local reconfirmLaunchModalData = asReconfirmLaunchModalData(p.playableUxTreatment.data) -- inferred equivalent call

				if not reconfirmLaunchModalData then
					flaggedMutedError(
						"PlayableUxTreatmentMissingData",
						`playableUxTreatment data is missing for treatment {PlayableUxTreatmentEnum.ReconfirmLaunchModal} on universeId {universeId}`
					)
					if FFlagLuaAppCloudClientPlayButtonOffer and p4 ~= nil then
						callback(p2, p3, p4)
					else
						callback(p2, p3)
					end

					callback2("GameLaunch")
					return
				end
				dispatch(
					OpenPlayButtonUpsellDialog(
						reconfirmLaunchModalData.titleText,
						reconfirmLaunchModalData.bodyText,
						reconfirmLaunchModalData.primaryActionText,
						reconfirmLaunchModalData.secondaryActionText,
						function()
							dispatch(closeCentralOverlay())
							if FFlagLuaAppCloudClientPlayButtonOffer then
								callback(p2, p3, { hasShownUpsell = true })
							else
								callback(p2, p3)
							end
						end,
						function()
							dispatch(closeCentralOverlay())
						end,
						function()
							dispatch(closeCentralOverlay())
						end
					)
				)

				callback2("ReconfirmLaunchModal")
			else
				flaggedMutedError(
					"PlayableUxTreatmentUnsupported",
					`playableUxTreatment treatment {p.playableUxTreatment.treatment} is unsupported for universeId {universeId}`
				)
				if FFlagLuaAppCloudClientPlayButtonOffer and p4 ~= nil then
					callback(p2, p3, p4)
				else
					callback(p2, p3)
				end

				callback2("GameLaunch")
			end
		end,
		{
			p,
			universeId,
			callback,
			callback2,
			dispatch,
		}
	)
end