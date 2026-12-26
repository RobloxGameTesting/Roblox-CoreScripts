local MomentsCommon = script:FindFirstAncestor("MomentsCommon")
local parent = MomentsCommon.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)
local Signals = require(parent.Signals)

local View = Foundation.View

local MediaTypes = require(MomentsCommon.Media.MediaTypes)
local mediaNodeRegistry = require(MomentsCommon.Media.mediaNodeRegistry)
local preloadFastInts = require(MomentsCommon.Media.Preload.preloadFastInts)
local FFlagMomentsPreloadScreenshotImageLabel = require(MomentsCommon.Flags.FFlagMomentsPreloadScreenshotImageLabel)

local function renderCorner(cornerRadius) -- 2 equivalent calls inferred from this helper
	if cornerRadius ~= nil then
		return (React.createElement("UICorner", { CornerRadius = cornerRadius }))
	end
	return nil
end

local function createScreenshotNode(data, p)
	local image = data.image
	assert(image ~= nil or data.imageContent ~= nil, "createScreenshotNode: screenshot content is required")
	local poster = data.poster
	local durationSeconds = data.durationSeconds or preloadFastInts.getScreenshotDurationSeconds()

	local imageContent = data.imageContent or Content.fromUri(image)
	local posterContent = data.posterContent or (if poster ~= nil then Content.fromUri(poster) else nil)

	local signal, fn = Signals.createSignal(0)
	local signal2, fn2 = Signals.createSignal(false)
	local signal3, fn3 = Signals.createSignal(nil)

	local flag = false
	local flag2 = false

	local heartbeatConnection = p.runService.Heartbeat:Connect(function(dt: number)
		if flag2 or not flag then
			return
		end
		local v = signal(false) + dt
		if v >= durationSeconds then
			v %= durationSeconds
		end
		fn(v)
	end)

	local function refreshLoaded() -- 1 equivalent call inferred from this helper
		local assetFetchStatus = p.contentProvider:GetAssetFetchStatus(image)
		fn2(assetFetchStatus == Enum.AssetFetchStatus.Success)
		fn3(
			if assetFetchStatus == Enum.AssetFetchStatus.Failure then `screenshot load failed: {assetFetchStatus.Name}` else nil
		)
	end
	local connection
	if image ~= nil then
		connection = p.contentProvider:GetAssetFetchStatusChangedSignal(image):Connect(refreshLoaded)
		refreshLoaded() -- inferred equivalent call
	else
		fn2(true)
	end

	local function assets() -- 1 equivalent call inferred from this helper
		if posterContent ~= nil then
			return { imageContent, posterContent }
		end
		return { imageContent }
	end

	local function download()
		if flag2 then
			return
		end

		if FFlagMomentsPreloadScreenshotImageLabel then
			local list = {}
			local instance
			if imageContent.Uri ~= nil then
				local imageLabel = Instance.new("ImageLabel")
				imageLabel.Image = imageContent.Uri
				instance = imageLabel
				table.insert(list, imageLabel)
			end
			if posterContent ~= nil and posterContent.Uri ~= nil then
				table.insert(list, posterContent.Uri)
			end
			if #list > 0 then
				p.contentProvider:PreloadAsync(list)
			end
			if instance ~= nil then
				instance:Destroy()
			end
			return
		end
		local uris = {}
		for _, v in assets() do -- inferred equivalent call
			if v.Uri ~= nil then
				table.insert(uris, v.Uri)
			end
		end
		if #uris > 0 then
			p.contentProvider:PreloadAsync(uris)
		end
	end

	local function play()
		flag = true
	end

	local function pause()
		flag = false
	end

	local function seek(value: number)
		fn(math.clamp(value, 0, durationSeconds))
	end

	local function getDuration()
		return durationSeconds
	end

	local function render(props)
		return React.createElement(
			View,
			{ tag = "size-full", ZIndex = 0 },
			{
				Poster = if posterContent ~= nil
					then React.createElement("ImageLabel", {
						BackgroundTransparency = 1,
						Size = UDim2.fromScale(1, 1),
						ScaleType = props.scaleType or Enum.ScaleType.Crop,
						ImageContent = posterContent,
						ZIndex = 1,
					}, {
						Corner = renderCorner(props.cornerRadius), -- inferred equivalent call
					})
					else nil,

				Base = React.createElement("ImageLabel", {
					BackgroundTransparency = 1,
					Size = UDim2.fromScale(1, 1),
					ScaleType = props.scaleType or Enum.ScaleType.Crop,
					ImageContent = imageContent,
					ZIndex = 2,
					ref = props.setSurface,
				}, {
					Corner = renderCorner(props.cornerRadius), -- inferred equivalent call
				}),
			}
		)
	end

	local function dispose()
		if flag2 then
			return
		end
		flag2 = true
		flag = false
		heartbeatConnection:Disconnect()
		if connection ~= nil then
			connection:Disconnect()
		end
	end

	return {
		id = data.id,
		kind = "screenshot",
		assets = assets,
		download = download,
		usesDecoder = false,
		zIndex = 0,
		render = render,
		play = play,
		pause = pause,
		seek = seek,
		dispose = dispose,
		getPosition = signal,
		getDuration = getDuration,
		getIsImageLoaded = signal2,
		getFailureReason = signal3,
	}
end

return {
	kind = "screenshot",
	create = createScreenshotNode,
}