local GamePlayButton = script:FindFirstAncestor("GamePlayButton")
local PlayButtonTypes = require(GamePlayButton.PlayButtonTypes)

local parent = GamePlayButton.Parent
local React = require(parent.React)
local useRoactService = require(parent.RobloxAppHooks).useRoactService
local AppEventIngestService = require(parent.RoactServiceTags).AppEventIngestService
local useDispatch = require(parent.RoactUtils).Hooks.RoactRodux.useDispatch
local unlockPlayIntent = require(parent.DiscoveryAnalytics).Events.unlockPlayIntent
local PlayabilityRodux = require(parent.PlayabilityRodux)
local CloudClientOffer = require(parent.CloudClientOffer)
local GetFFlagLuaAppEnableVirtualEventPlaceId = require(parent.SharedFlags).GetFFlagLuaAppEnableVirtualEventPlaceId

return function(universeId, p, p2, p3, pageName: string?, callback)
	local roactService = useRoactService(AppEventIngestService)
	local dispatch = useDispatch()
	local ref = React.useRef(nil)

	React.useEffect(function()
		return function()
			if not CloudClientOffer.FFlagLuaAppCloudClientOfferSurvivesUnmount then
				local current = ref.current
				if current ~= nil then
					CloudClientOffer.GetCloudClientOfferStore(false).cancel(current)
				end
			end
		end
	end, {})

	return React.useCallback(
		function(callback2, p4: string?, p5)
			local fFlagLuaAppEnableVirtualEventPlaceId = GetFFlagLuaAppEnableVirtualEventPlaceId()
			local v = if fFlagLuaAppEnableVirtualEventPlaceId then p ~= nil and p2 ~= nil else p2 ~= nil
			if not v or p5 ~= nil and p5.hasShownUpsell == true then
				if CloudClientOffer.FFlagLuaAppCloudClientOfferSurvivesUnmount then
					CloudClientOffer.GetCloudClientOfferStore(false).cancelPending()
				end
				callback(callback2, p4, p5)
				return
			end

			local v2 = if fFlagLuaAppEnableVirtualEventPlaceId then p else p2
			local cloudClientOfferStore = CloudClientOffer.GetCloudClientOfferStore(false)
			local current = cloudClientOfferStore.request(tostring(v2), function(p)
				ref.current = nil
				if p.kind == "Stream" then
					callback(callback2, p4, {
						cloudClientReservation = {
							reservationToken = p.offer.reservationToken,
							offerKind = p.offer.kind,
						},
					})
				elseif p.kind == "Local" then
					callback(callback2, p4)
				end
			end, function(p)
				ref.current = nil
				dispatch(CloudClientOffer.OpenCloudClientOfferSheet(cloudClientOfferStore, p))
				unlockPlayIntent(roactService, {
					universeId = universeId,
					upsellName = p.kind,
					playabilityStatus = p3 and p3.playabilityStatus or nil,
					pageName = pageName,
				})
			end)
			if current ~= nil then
				ref.current = current
			end
		end,
		{ universeId, p, p2, p3, pageName, callback, dispatch, roactService }
	)
end