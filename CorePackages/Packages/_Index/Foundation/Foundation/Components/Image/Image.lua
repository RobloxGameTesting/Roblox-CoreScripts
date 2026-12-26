local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local FoundationCloudAssets = require(parent.FoundationCloudAssets)
local FoundationImages = require(parent.FoundationImages)
local React = require(parent.React)
local ReactIs = require(parent.ReactIs)

local useOnLoaded = require(script.Parent.useOnLoaded)

local Assets = FoundationCloudAssets.Assets
local Interactable = require(Foundation.Components.Interactable)
local Images = FoundationImages.Images
local IconImages_DEPRECATED = FoundationImages.IconImages_DEPRECATED

local getScaledSlice = require(script.Parent.ImageSet.getScaledSlice)
local isCloudAsset = require(script.Parent.CloudAsset.isCloudAsset)
local isFoundationImage = require(script.Parent.ImageSet.isFoundationImage)

local GuiObjectChildren = require(Foundation.Utility.GuiObjectChildren)
local Types = require(Foundation.Components.Types)
local indexBindable = require(Foundation.Utility.indexBindable)
local useDefaultTags = require(Foundation.Utility.useDefaultTags)
local withDefaults = require(Foundation.Utility.withDefaults)
local withGuiObjectProps = require(Foundation.Utility.withGuiObjectProps)

local useStyleTags = require(Foundation.Providers.Style.useStyleTags)

local options = {
	AutoLocalize = false,
	AutoButtonColor = false,
	BorderSizePixel = 0,
	isDisabled = false,
}

local function getAspectRatio(size: Vector2): number -- 2 equivalent calls inferred from this helper
	return size.X / size.Y
end

local DEV__ = _G.__DEV__ == true

local function getFoundationImageAsset(key: string) -- 3 equivalent calls inferred from this helper
	local entry = IconImages_DEPRECATED[key]
	if entry then
		return entry
	end

	if DEV__ then
		return Images[key]
	end

	return rawget(Images, key)
end

local function shouldUseFoundationSlice(p: string) -- 2 equivalent calls inferred from this helper
	if not isFoundationImage(p) then
		return false
	end

	return isCloudAsset(p) or getFoundationImageAsset(p) ~= nil -- inferred equivalent call
end

local function Image(p, ref)
	local button = withDefaults(p, options)

	local hasOnStateChanged = button.onStateChanged ~= nil
		or button.onActivated ~= nil
		or button.onSecondaryActivated ~= nil

	local aspectRatio = button.aspectRatio

	local state, setState = React.useState(false)
	React.useEffect(function()
		if not ReactIs.isBinding(button.Image) then
			return
		end

		local image = button.Image
		setState(isCloudAsset(image:getValue()))

		local fn = React.__subscribeToBinding(image, function(p: string)
			setState(isCloudAsset(p))
		end)

		return function()
			fn()
		end
	end, { button.Image, aspectRatio })

	local image, imageRectOffset, imageRectSize, aspectRatio2 = React.useMemo(
		function()
			local v = button.Image

			local offset = if button.imageRect then button.imageRect.offset else nil

			local size = if button.imageRect then button.imageRect.size else nil

			local aspectRatio2 = aspectRatio

			if ReactIs.isBinding(button.Image) then
				local function getImageBindingValue(kind: string) -- 4 equivalent calls inferred from this helper
					return button.Image:map(function(key: string)
						if isFoundationImage(key) then
							if isCloudAsset(key) then
								local asset = Assets[key]
								if kind == "Image" then
									return asset.assetId
								elseif kind == "AspectRatio" then
									return getAspectRatio(asset.size) -- inferred equivalent call
								end
								return nil
							end
							local foundationImageAsset = getFoundationImageAsset(key) -- inferred equivalent call
							if kind == "AspectRatio" then
								return aspectRatio
							elseif foundationImageAsset then
								return foundationImageAsset[kind]
							end
							if kind == "Image" then return key end
							return nil
						elseif kind == "Image" then
							return key
						elseif kind == "ImageRectOffset" and button.imageRect then
							return button.imageRect.offset
						elseif kind == "ImageRectSize" and button.imageRect then
							return button.imageRect.size
						end
						return nil
					end)
				end

				local v2 = if state then getImageBindingValue("AspectRatio") else aspectRatio -- inferred equivalent call
				return
					getImageBindingValue("Image"), -- inferred equivalent call
					getImageBindingValue("ImageRectOffset"), -- inferred equivalent call
					getImageBindingValue("ImageRectSize"), -- inferred equivalent call
					v2
			end

			if typeof(button.Image) == "string" and isFoundationImage(button.Image) then
				if isCloudAsset(button.Image) then
					local asset = Assets[button.Image]
					v = asset.assetId
					aspectRatio2 = getAspectRatio(asset.size) -- inferred equivalent call
				else
					local foundationImageAsset = getFoundationImageAsset(button.Image) -- inferred equivalent call
					if foundationImageAsset then
						v = foundationImageAsset.Image
						offset = foundationImageAsset.ImageRectOffset
						size = foundationImageAsset.ImageRectSize
					end
				end
			end

			return v, offset, size, aspectRatio2
		end,
		{
			button.Image,
			button.imageRect,
			state,
			aspectRatio,
			Images,
		}
	)

	local sliceCenter, sliceScale
	local scaleType = button.ScaleType
	if button.slice then
		if ReactIs.isBinding(button.Image) then
			local mapped = button.Image:map(function(value: string)
				if shouldUseFoundationSlice(value) then -- inferred equivalent call
					return getScaledSlice(button.slice.center, button.slice.scale)
				end
				return button.slice
			end)

			sliceCenter = mapped:map(function(value)
				return value.center
			end)
			sliceScale = mapped:map(function(value)
				return value.scale
			end)
		elseif typeof(button.Image) == "string" then
			if shouldUseFoundationSlice(button.Image) then -- inferred equivalent call
				local scaledSlice = getScaledSlice(button.slice.center, button.slice.scale)
				sliceCenter = scaledSlice.center
				sliceScale = scaledSlice.scale
			else
				sliceCenter = button.slice.center
				sliceScale = button.slice.scale
			end
		end
		scaleType = Enum.ScaleType.Slice
	end

	button.aspectRatio = aspectRatio2

	local text = button.backgroundStyle ~= nil and "gui-object-defaults x-default-transparency" or "gui-object-defaults"

	local defaultTags = useDefaultTags(button.tag, text)
	local styleTags = useStyleTags(defaultTags)
	useOnLoaded(image, button.onLoaded)

	local imageContent = React.useMemo(function()
		if ReactIs.isBinding(button.ImageContent) then
			return button.ImageContent:map(
				function(value)
					if typeof(value) == "string" then
						return Content.fromUri(value)
					end
					return value
				end
			)
		end
		if typeof(button.ImageContent) == "string" then
			return Content.fromUri(button.ImageContent)
		end
		return button.ImageContent
	end, { button.ImageContent })

	local component = hasOnStateChanged and "ImageButton" or "ImageLabel"
	local props = withGuiObjectProps(button, {
		AutoButtonColor = if component == "ImageButton" then button.AutoButtonColor else nil,
		Image = image,
		ImageContent = imageContent,
		ImageColor3 = if button.imageStyle then indexBindable(button.imageStyle, "Color3") else nil,
		ImageTransparency = if button.imageStyle then indexBindable(button.imageStyle, "Transparency") else nil,
		ImageRectOffset = imageRectOffset,
		ImageRectSize = imageRectSize,
		ResampleMode = button.ResampleMode,
		ScaleType = scaleType,
		SliceCenter = sliceCenter,
		SliceScale = sliceScale,
		TileSize = button.TileSize,

		ref = ref,
		[React.Tag] = styleTags,
	})
	local currentComponent = component

	if hasOnStateChanged then
		currentComponent = Interactable
		props.component = component
		props.onActivated = button.onActivated
		props.onSecondaryActivated = button.onSecondaryActivated
		props.onStateChanged = button.onStateChanged
		props.stateLayer = button.stateLayer
		props.isDisabled = button.isDisabled
		props.cursor = button.cursor
	end

	return React.createElement(currentComponent, props, GuiObjectChildren(button))
end

return React.memo(React.forwardRef(Image))