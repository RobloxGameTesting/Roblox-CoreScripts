local AvatarExperienceCatalog = script:FindFirstAncestor("AvatarExperienceCatalog")
local parent = AvatarExperienceCatalog.Parent

local Players = game:GetService("Players")

local React = require(parent.React)
local AvatarExperienceNavigation = require(parent.AvatarExperienceNavigation)
local useAvatarRoute = AvatarExperienceNavigation.AvatarRoute.Hooks.useAvatarRoute

local AvatarExperienceFlags = require(parent.AvatarExperienceFlags)
local FFlagAXCatalogOffersClearOnLogout = AvatarExperienceFlags.FFlagAXCatalogOffersClearOnLogout

local createCatalogOffersBannerStore = require(AvatarExperienceCatalog.Stores.createCatalogOffersBannerStore)
local catalogOffersBannerImpressionsStore = require(AvatarExperienceCatalog.Stores.catalogOffersBannerImpressionsStore)
local getLocalUserId = require(AvatarExperienceCatalog.Utils.getLocalUserId)

local function useCatalogOffersBannerOffersFetch(data, p)
	if FFlagAXCatalogOffersClearOnLogout then
		React.useEffect(function()
			local offers

			if not data.getHasCompletedOffersFetch(false) and not data.getOffersFetchInProgress(false) then
				offers = data.fetchOffers(p)
			end

			local lastLocalUserId = getLocalUserId(Players)

			local function handle()
				local localUserId = getLocalUserId(Players)
				if localUserId == lastLocalUserId then
					return
				end
				lastLocalUserId = localUserId

				if offers then
					offers()
					offers = nil
				end
				data.setPayload(nil)
				data.setDismissed(false)

				catalogOffersBannerImpressionsStore.clearOfferIds()

				if localUserId ~= nil and localUserId ~= "-1" then
					offers = data.fetchOffers(p)
				end
			end

			local userIdChangedConnection
			local function bindUserIdSignal() -- 1 equivalent call inferred from this helper
				if userIdChangedConnection then
					userIdChangedConnection:Disconnect()
					userIdChangedConnection = nil
				end
				local localPlayer = Players.LocalPlayer
				if localPlayer ~= nil then
					userIdChangedConnection = localPlayer:GetPropertyChangedSignal("UserId"):Connect(handle)
				end
			end

			if userIdChangedConnection then
				userIdChangedConnection:Disconnect()
				userIdChangedConnection = nil
			end
			local localPlayer = Players.LocalPlayer
			if localPlayer ~= nil then
				userIdChangedConnection = localPlayer:GetPropertyChangedSignal("UserId"):Connect(handle)
			end

			local localPlayerChangedConnection = Players:GetPropertyChangedSignal("LocalPlayer"):Connect(function()
				bindUserIdSignal() -- inferred equivalent call
				handle()
			end)

			return function()
				if offers then
					offers()
					offers = nil
				end
				if userIdChangedConnection then
					userIdChangedConnection:Disconnect()
					userIdChangedConnection = nil
				end
				localPlayerChangedConnection:Disconnect()
			end
		end, { data, p })
	else
		React.useEffect(function()
			if data.getHasCompletedOffersFetch(false) or data.getOffersFetchInProgress(false) then
				return function() end
			end

			return data.fetchOffers(p)
		end, { p, data })
	end

	local ref = React.useRef(true)
	local avatarRoute = useAvatarRoute()
	React.useEffect(function()
		local isVisible = avatarRoute ~= nil and avatarRoute.isVisible
		if isVisible and not ref.current then
			data.fetchOffers(p)
		end

		ref.current = isVisible
	end, { p, data, avatarRoute })
end

return useCatalogOffersBannerOffersFetch