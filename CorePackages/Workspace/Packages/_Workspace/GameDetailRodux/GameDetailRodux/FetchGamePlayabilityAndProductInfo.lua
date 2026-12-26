local GameDetailRodux = script:FindFirstAncestor("GameDetailRodux")
local parent = GameDetailRodux.Parent
local Promise = require(parent.Promise)
local PlayabilityStatusEnum = require(parent.DiscoveryTypes).PlayabilityStatusEnum
local apiFetchPlayabilityStatus = require(parent.PlayabilityRodux).PlayabilityStatus.ApiFetchPlayabilityStatus
local PerformFetch = require(parent.Http).PerformFetch
local FetchGamesProductInfo = require(parent.GameProductInfoRodux).FetchGamesProductInfo

local function keyMapper(p) -- 2 equivalent calls inferred from this helper
	return "luaapp.playability-and-productinfo." .. p
end

local FetchGamePlayabilityAndProductInfo = {}

FetchGamePlayabilityAndProductInfo.KeyMapper = keyMapper

function FetchGamePlayabilityAndProductInfo.Fetch(p, value)
	assert(type(value) == "string", "FetchPlayabilityAndProductInfo thunk expects universeId to be a string")

	return PerformFetch.Single(keyMapper(value), function(object) -- inferred equivalent call
		return object:dispatch(apiFetchPlayabilityStatus.Fetch(p, { value }))
			:andThen(function(dict)
				local entry = dict[apiFetchPlayabilityStatus.KeyMapper(value)]
				local unwrapped = entry:unwrap()
				if unwrapped then
					local entry2 = object:getState().PlayabilityStatus[value]

					if
						entry2.isPlayable == false
						and (
							entry2.playabilityStatus == PlayabilityStatusEnum.PurchaseRequired
							or entry2.playabilityStatus == PlayabilityStatusEnum.FiatPurchaseRequired
						)
					then
						return object:dispatch(FetchGamesProductInfo.Fetch(p, { value }))
							:andThen(function(dict)
								local entry = dict[FetchGamesProductInfo.KeyMapper(value)]
								local unwrapped = entry:unwrap()
								if unwrapped then
									return Promise.resolve(entry2.playabilityStatus)
								end
								return Promise.reject()
							end)
					end

					return Promise.resolve(entry2.playabilityStatus)
				end

				return Promise.reject()
			end)
	end)
end

function FetchGamePlayabilityAndProductInfo.GetFetchingStatus(p, p2)
	return PerformFetch.GetStatus(p, keyMapper(p2)) -- inferred equivalent call
end

return FetchGamePlayabilityAndProductInfo