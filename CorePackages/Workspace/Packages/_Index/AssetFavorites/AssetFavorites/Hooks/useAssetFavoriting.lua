local AssetFavorites = script:FindFirstAncestor("AssetFavorites")

local Cryo = require(AssetFavorites.Parent.Cryo)
local React = require(AssetFavorites.Parent.React)
local StatusCodes = require(AssetFavorites.Parent.Http).StatusCodes
local HttpRequest = require(AssetFavorites.Parent.HttpRequest)

local FFlagLuaAppDefaultHttpRetry = require(AssetFavorites.Parent.SharedFlags).FFlagLuaAppDefaultHttpRetry
local useLocalUserId = require(AssetFavorites.Hooks.useLocalUserId)
local GetFavoriteForAsset = require(AssetFavorites.Requests.GetFavoriteForAsset)
local PostFavoriteForAsset = require(AssetFavorites.Requests.PostFavoriteForAsset)
local DeleteFavoriteForAsset = require(AssetFavorites.Requests.DeleteFavoriteForAsset)
local LuauPolyfill = require(AssetFavorites.Parent.LuauPolyfill)
local Promise = require(AssetFavorites.Parent.Promise)
local logger = require(AssetFavorites.logger)

local useCallback = React.useCallback
local useEffect = React.useEffect
local useState = React.useState
local useRef = React.useRef
local useMemo = React.useMemo

local config = HttpRequest.config({
	requestFunction = HttpRequest.requestFunctions.RequestInternal,
	maxRetryCount =
		if FFlagLuaAppDefaultHttpRetry then game:DefineFastInt("UseAssetFavoritingHttpRetryCount", 4) else nil,
})

local function useAssetFavoriting(p)
	local localUserId = useLocalUserId()
	local state, setState = useState({})
	local ref = useRef({})

	local callback = useCallback(function(p: number?): boolean
		if not p then
			return false
		end

		if p <= 0 or p % 1 ~= 0 then
			logger:warning(`validation failed (assetId must be a positive int, got {p})`)
			return false
		end

		if not localUserId or localUserId <= 0 then
			logger:warning(`validation failed (userId must be a positive int, got {localUserId})`)
			return false
		end
		return true
	end, { localUserId })

	local getAll = useCallback(function()
		return state
	end, { state })

	local getByAssetId = useCallback(function(p: number)
		local entry = state[tostring(p)]
		return entry ~= nil and entry
	end, { state })

	local callback2 = useCallback(function(p: number)
		return state[tostring(p)] ~= nil
	end, { state })

	local isLoading = useCallback(function(p: number)
		return ref.current[tostring(p)] ~= nil
	end, {})

	local callback3 = useCallback(function(p: number, flag: boolean)
		setState(function(p2)
			local clone = table.clone(p2)
			clone[tostring(p)] = flag
			return clone
		end)
	end, {})

	local toggleFavorite = useCallback(function(p: number)
		if not callback(p) then
			return Promise.resolve(nil)
		end

		local result = getByAssetId(p)

		callback3(p, not result)

		local v
		if result then
			v = DeleteFavoriteForAsset(config, tostring(localUserId), tostring(p))
		else
			v = PostFavoriteForAsset(config, tostring(localUserId), tostring(p))
		end

		return v:catch(function(err)
			callback3(p, result)
			logger:warning(err.StatusMessage)
		end)
			:andThenReturn(not result)
	end, { localUserId, callback, getByAssetId })

	local result = useMemo(function()
		return Cryo.List.filter(p, function(p: number)
			return callback(p) and not callback2(p) and not isLoading(p)
		end)
	end, Cryo.List.join(p, { callback2, isLoading, callback }))

	useEffect(function()
		for _, v in result do
			local text = tostring(v)

			ref.current[text] = true
			callback3(v, false)
			logger:debug(`fetching initial favorite status for asset {v}`)

			GetFavoriteForAsset(config, tostring(localUserId), text)
				:andThen(function(p)
					if p.responseCode == StatusCodes.OK and p.responseBody then
						callback3(v, true)
					end
				end)
				:catch(function(err)
					logger:warning(err.StatusMessage)
				end)
				:finally(function()
					ref.current[text] = nil
				end)
		end
	end, { result, localUserId })

	return {
		getAll = getAll,
		getByAssetId = getByAssetId,
		toggleFavorite = toggleFavorite,
		isLoading = isLoading,
	}
end

return useAssetFavoriting