local Package = script.Parent.Parent
local parent = Package.Parent

local CapturesCommonNetworking = require(Package.Networking).CapturesCommonNetworking
local React = require(parent.React)
local RoactUtils = require(parent.RoactUtils)

local AssetType = require(Package.Enums.AssetType)
local ThumbnailState = require(Package.Enums.ThumbnailState)
local useDispatch = RoactUtils.Hooks.RoactRodux.useDispatch
local useEffect = React.useEffect
local useState = React.useState

local defineFastInt = game:DefineFastInt("ContentPostsThumbnailsInitialDelayTimeMs", 100)
local defineFastInt2 = game:DefineFastInt("ContentPostsThumbnailsMaxRetries", 10)

local function makeThumbnailRequest(dispatch, assetId: number, size: string)
	return dispatch(CapturesCommonNetworking.GetThumbnailByAssetId.API({
		assetId = assetId,
		assetType = AssetType.Screenshot,
		size = size,
	}))
		:andThen(function(p)
			local entry = p.responseBody.data[1]

			if entry.imageUrl and entry.imageUrl ~= "" and entry.state == ThumbnailState.Completed then
				return entry.imageUrl
			end
			return nil
		end)
		:catch(function(_)
			return nil
		end)
		:await()
end

local function usePostThumbnail(assetId: number?, p: number, p2: number)
	local dispatch = useDispatch()

	local state, setState = useState("")
	local state2, setState2 = useState(false)

	local text = tostring(p) .. "x" .. tostring(p2)

	useEffect(function()
		local done = false
		local currentDefineFastInt = defineFastInt
		local currentDefineFastInt2 = defineFastInt2

		setState2(false)
		setState("")

		if not assetId then
			return
		end

		task.spawn(function()
			while not done and currentDefineFastInt2 > 0 do
				local thumbnailRequest, v = makeThumbnailRequest(dispatch, assetId, text)
				if done then
					break
				end
				if thumbnailRequest and v then
					setState(v)
					setState2(true)
					return
				end

				task.wait(currentDefineFastInt / 1000)
				currentDefineFastInt *= 2
				currentDefineFastInt2 -= 1
			end
		end)

		return function()
			done = true
		end
	end, { assetId, text })

	return state, state2
end

return usePostThumbnail