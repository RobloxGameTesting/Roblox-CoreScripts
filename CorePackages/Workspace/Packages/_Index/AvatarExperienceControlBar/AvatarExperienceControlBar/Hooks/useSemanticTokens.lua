local AvatarExperienceControlBar = script:FindFirstAncestor("AvatarExperienceControlBar")

local parent = AvatarExperienceControlBar.Parent
local Foundation = require(parent.Foundation)

local function useSemanticTokens()
	local tokens = Foundation.Hooks.useTokens()

	return {
		defaultIconContainerSize = tokens.Size.Size_900,
		defaultIconSize = tokens.Size.Size_900,

		defaultLegacyIconSize = tokens.Size.Size_600,
		closeIconSize = tokens.Size.Size_600,

		activeIconBackgroundStyle = tokens.Color.Shift.Shift_400,
		hoverIconBackgroundStyle = tokens.Color.Shift.Shift_200,

		thumbnailBackgroundStyle = tokens.Color.Surface.Surface_200,
		tooltipBackgroundStyle = tokens.Color.Surface.Surface_300,

		hoverThumbnailBackgroundStyle = tokens.Color.Shift.Shift_400,
		imageBorderFocusStyle = tokens.Color.ActionEmphasis.Background.Color3,
		borderStrokeThickness = tokens.Stroke.Standard,
		borderStrokeTransparency = 0.5,

		defaultIconTextButtonRadius = tokens.Size.Size_200,
		iconTextButtonIconContainerSize = tokens.Size.Size_900,
		textButtonPaddingLeft = tokens.Size.Size_200,

		textButtonPaddingRight = tokens.Size.Size_400,
		textButtonPaddingY = tokens.Size.Size_150,

		contentForegroundStyle = tokens.Color.Content.Emphasis,
		contentDisabledTransparency = 0.68,

		menuBackgroundStyle = tokens.Color.OverMedia.OverMedia_0,

		defaultIconTextMenuRadius = tokens.Size.Size_200,

		iconOnlyMenuItemGap = tokens.Size.Size_150,
	}
end

return useSemanticTokens