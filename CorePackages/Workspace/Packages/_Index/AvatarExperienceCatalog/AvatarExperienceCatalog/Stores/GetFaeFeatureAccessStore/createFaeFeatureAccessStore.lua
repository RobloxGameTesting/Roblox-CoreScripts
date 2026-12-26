local AvatarExperienceCatalog = script:FindFirstAncestor("AvatarExperienceCatalog")
local parent = AvatarExperienceCatalog.Parent

local Signals = require(parent.Signals)
local Promise = require(parent.Promise)
local LuauPolyfill = require(parent.LuauPolyfill)

local getFaeStatus = require(AvatarExperienceCatalog.Api.GetFaeStatus.getFaeStatus).getFaeStatus

local function createFaeFeatureAccessStore()
	local signal, fn = Signals.createSignal(false)
	local signal2, fn2 = Signals.createSignal(false)

	local signal3, fn3 = Signals.createSignal("idle")

	local function fetch(p)
		fn3("pending")
		local faeStatus = getFaeStatus(p)
		return Promise.resolve(faeStatus)
			:andThen(function(p)
				if not p then
					return Promise.reject()
				end
				local isGranted, isGranted2 = false, false
				for _, feature in p.features do
					if feature.featureName == "AllowFaeItemToBeClaimed" then
						isGranted = feature.access == "Granted"
					elseif feature.featureName == "ShowFaeUpsellInMarketplace" then
						isGranted2 = feature.access == "Granted"
					end
				end
				fn(isGranted)
				fn2(isGranted2)
				fn3("success")
				return Promise.resolve()
			end)
			:catch(function(err)
				fn3("idle")
				return Promise.reject(err)
			end)
	end

	local function reset()
		fn(false)
		fn2(false)
		fn3("idle")
	end

	return {
		getCanClaimFaeItem = signal,
		getShowFaeUpsell = signal2,
		getFetchStatus = signal3,
		fetch = fetch,
		reset = reset,
	}
end

return createFaeFeatureAccessStore