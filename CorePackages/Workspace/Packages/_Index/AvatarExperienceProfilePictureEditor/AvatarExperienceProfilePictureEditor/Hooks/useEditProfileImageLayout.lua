local AvatarExperienceProfilePictureEditor = script:FindFirstAncestor("AvatarExperienceProfilePictureEditor")
local parent = AvatarExperienceProfilePictureEditor.Parent

local Constants = require(AvatarExperienceProfilePictureEditor.Constants)
local computeCutoutFieldOfViewDeg = require(AvatarExperienceProfilePictureEditor.Shared.computeCutoutFieldOfViewDeg)
local RobloxAppHooks = require(parent.RobloxAppHooks)
local useDeviceOrientation = RobloxAppHooks.useDeviceOrientation
local useScreenSize = RobloxAppHooks.useScreenSize
local FFlagSplitPaneProfileEditFillPane = require(parent.SharedFlags).FFlagSplitPaneProfileEditFillPane

local function computeVisiblePeekabooPreviewHeight(a: number, b: number) -- 1 equivalent call inferred from this helper
	return a + b + Constants.StackedPreviewBottomMargin
end

local function computeEditProfileImageLayout(data)
	local mode = data.deviceOrientation == "Landscape" and "split" or "stacked"
	local safeWidth = data.screenSize.X - data.guiInset.left - data.guiInset.right
	local y = data.screenSize.Y - data.guiInset.top - data.guiInset.bottom
	local v
	if mode == "split" then
		v = math.floor(safeWidth * Constants.SplitControlsPaneWidthScale + 0.5)
	else
		v = 0
	end

	local previewWidth = safeWidth - v
	local rounded = math.floor(math.min(previewWidth * (2 / 3), y * 0.375) + 0.5)
	local v2 = if mode == "split" then 72 else 36
	local sum = data.guiInset.top + v2
	local closeButtonTopOffset = data.guiInset.top + 12
	local visiblePreviewHeight = if mode == "split" then y else computeVisiblePeekabooPreviewHeight(sum, rounded) -- inferred equivalent call

	local cutoutFieldOfViewDeg = computeCutoutFieldOfViewDeg({
		viewportHeightPix = y,
		cutoutTopOffsetPix = sum,
		cutoutDiameterPix = rounded,
	})

	return {
		mode = mode,
		safeWidth = safeWidth,
		previewWidth = previewWidth,
		previewHeight = y,
		visiblePreviewHeight = visiblePreviewHeight,
		cutoutSize = rounded,
		cutoutTopOffset = sum,
		closeButtonTopOffset = closeButtonTopOffset,
		cutoutFieldOfViewDeg = cutoutFieldOfViewDeg,
	}
end

local function useEditProfileImageLayout(p)
	local deviceOrientation = useDeviceOrientation()
	local screenSize = useScreenSize()

	if FFlagSplitPaneProfileEditFillPane then
		local containerSize = p.containerSize

		local deviceOrientation2
		if containerSize then
			deviceOrientation2 = containerSize.X > containerSize.Y and "Landscape" or nil
		else
			deviceOrientation2 = deviceOrientation
		end

		return computeEditProfileImageLayout({
			guiInset = p.guiInset,
			deviceOrientation = deviceOrientation2,
			screenSize = containerSize or screenSize,
		})
	end

	return computeEditProfileImageLayout({
		guiInset = p.guiInset,
		deviceOrientation = deviceOrientation,
		screenSize = screenSize,
	})
end

return {
	useEditProfileImageLayout = useEditProfileImageLayout,
	computeEditProfileImageLayout = computeEditProfileImageLayout,
}