local RunService = game:GetService("RunService")

local MomentsCommon = script:FindFirstAncestor("MomentsCommon")
local parent = MomentsCommon.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)

local Image = Foundation.Image

local ReactionSize = require(MomentsCommon.Enums.ReactionSize)
local ReactionType = require(MomentsCommon.Enums.ReactionType)

local AnimationData = require(script.Parent.AnimationData)
local ReactionAnimation = require(script.Parent.ReactionAnimation)
local ReactionAssets = require(script.Parent.ReactionAssets)

local set = {}

local function warnMissingAnimation(key: string) -- 1 equivalent call inferred from this helper
	if set[key] then
		return
	end

	warn(`Reaction animation missing for {key}`)
	set[key] = true
end

local function getStaticImageData(reactionType, size)
	local staticImageUri = ReactionAssets.getStaticImageUri(reactionType, size)

	if staticImageUri == nil then
		return nil
	end
	return {
		Image = staticImageUri,
		ImageRectSize = Vector2.new(0, 0),
		ImageRectOffset = Vector2.new(0, 0),
	}
end

local function setFrame(animationData, p: number, ref, setOffset, setSize) -- 3 equivalent calls inferred from this helper
	local frameRect = ReactionAnimation.getFrameRect(animationData, p)
	ref.current = frameRect.frameIndex
	setOffset(frameRect.offset)
	setSize(frameRect.size)
end

local function Reaction(props, p)
	local assetKey = ReactionAssets.getAssetKey(props.reactionType)
	local animationData = if assetKey ~= nil then AnimationData(assetKey) else nil
	local staticImageData = React.useMemo(function()
		return getStaticImageData(props.reactionType, props.size)
	end, { props.reactionType, props.size })
	local sizePixels = ReactionAssets.getSizePixels(props.size)
	local flag = assetKey ~= nil and animationData ~= nil

	local state, setState = React.useState(false)
	local v = if props.isPlaying ~= nil then props.isPlaying else state
	local v2 = v and flag

	local v3 = if staticImageData ~= nil then staticImageData.ImageRectOffset else Vector2.zero
	local v4 = if staticImageData ~= nil then staticImageData.ImageRectSize else Vector2.zero
	local offset, setOffset = React.useBinding(v3)
	local size, setSize = React.useBinding(v4)

	local ref = React.useRef(1)
	local ref2 = React.useRef(0)
	local ref3 = React.useRef(false)

	React.useEffect(
		function()
			if v2 and animationData ~= nil then
				ref2.current = 0
				ref3.current = false
				setFrame(animationData, 1, ref, setOffset, setSize) -- inferred equivalent call
			elseif staticImageData ~= nil then
				ref2.current = 0
				ref3.current = false
				ref.current = 1
				setOffset(staticImageData.ImageRectOffset)
				setSize(staticImageData.ImageRectSize)
			end

			if v and not flag then
				warnMissingAnimation(assetKey or tostring(props.reactionType)) -- inferred equivalent call
			end
		end,
		{
			v2,
			animationData,
			staticImageData,
			props.reactionType,
			v,
			props.loop,
			flag,
			assetKey,
		}
	)

	React.useEffect(function()
		if not v2 or animationData == nil then
			return nil
		end

		local heartbeatConnection = RunService.Heartbeat:Connect(function(dt: number)
			if ref3.current then
				return
			end

			ref2.current += dt

			if not props.loop and ref2.current >= ReactionAnimation.getDurationSeconds(animationData) then
				setFrame(animationData, animationData.frameCount, ref, setOffset, setSize) -- inferred equivalent call
				ref3.current = true
				setState(false)
				return
			end

			local frameIndex = ReactionAnimation.getFrameIndex(animationData, ref2.current, props.loop == true)
			if frameIndex ~= ref.current then
				setFrame(animationData, frameIndex, ref, setOffset, setSize) -- inferred equivalent call
			end
		end)

		return function()
			heartbeatConnection:Disconnect()
		end
	end, { v2, animationData, props.loop })

	React.useImperativeHandle(p, function()
		return {
			start = function()
				if props.isPlaying == nil then
					setState(true)
				end
			end,
			stop = function()
				if props.isPlaying == nil then
					setState(false)
				end
			end,
		}
	end, { props.isPlaying })

	local image
	if v2 and assetKey ~= nil then
		image = ReactionAssets.getAnimatedImageUri(assetKey)
	elseif staticImageData ~= nil then
		image = staticImageData.Image
	end

	if image == nil or sizePixels == nil then
		return nil
	end

	return React.createElement(Image, {
		AnchorPoint = props.AnchorPoint,
		BackgroundTransparency = 1,
		Image = image,
		LayoutOrder = props.LayoutOrder,
		Position = props.Position,
		ScaleType = Enum.ScaleType.Fit,
		Size = UDim2.fromOffset(sizePixels, sizePixels),
		Visible = props.Visible,
		ZIndex = props.ZIndex,
		scale = props.scale,
		imageRect = {
			offset = offset,
			size = size,
		},
		imageStyle = props.imageStyle,
		testId = props.testId,
	})
end

return React.memo(React.forwardRef(Reaction))