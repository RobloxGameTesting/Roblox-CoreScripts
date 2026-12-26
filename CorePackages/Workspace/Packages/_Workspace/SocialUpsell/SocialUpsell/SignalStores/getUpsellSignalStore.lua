local SocialUpsell = script:FindFirstAncestor("SocialUpsell")
local parent = SocialUpsell.Parent

local Cryo = require(parent.Cryo)
local Signals = require(parent.Signals)

local UpsellEntrySurfaceType = require(SocialUpsell.Analytics.Enum.UpsellEntrySurfaceType)
local SocialUpsellType = require(SocialUpsell.Enum.SocialUpsellType)
local Types = require(SocialUpsell.Types)

local result

local function createUpsellSignalStore()
	local upsellBannerDataStores = {}

	local function getOrCreateUpsellBannerDataStore(key) -- 2 equivalent calls inferred from this helper
		local upsellBannerDataStore = upsellBannerDataStores[key]
		if upsellBannerDataStore == nil then
			local signal, setBannerData = Signals.createSignal(nil)
			upsellBannerDataStore = {
				getBannerData = signal,
				setBannerData = setBannerData,
			}
			upsellBannerDataStores[key] = upsellBannerDataStore
		end
		return upsellBannerDataStore
	end

	local function getUpsellBannerDataGetter(p)
		return getOrCreateUpsellBannerDataStore(p).getBannerData -- inferred equivalent call
	end

	local function setUpsellBannerData(p, key, value)
		getOrCreateUpsellBannerDataStore(p).setBannerData(function(options) -- inferred equivalent call
			local none = if value ~= nil then { isVisible = true } else Cryo.None
			local joined = Cryo.Dictionary.join(options or {}, { [key] = none })
			return if next(joined) ~= nil then joined else nil
		end)
	end

	return {
		getUpsellBannerDataGetter = getUpsellBannerDataGetter,
		setUpsellBannerData = setUpsellBannerData,
	}
end

return function()
	if result == nil then
		result = Signals.createComputed(createUpsellSignalStore)(false)
	end
	return result
end