local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent
local parent4 = parent3.Parent
local parent5 = parent4.Parent
local UIBloxConfig = require(parent4.UIBloxConfig)

local Cryo = require(parent5.Cryo)
local React = require(parent5.React)
local Foundation = require(parent5.Foundation)
local normalizeFontFace = Foundation.Utility.normalizeFontFace

local Label = require(parent4.Core.ImageSet.ImageSetComponent).Label
local GenericTextLabel = require(parent4.Core.Text.GenericTextLabel.GenericTextLabel)
local useStyle = require(parent4.Core.Style.useStyle)
local StyleTypes = require(parent4.App.Style.StyleTypes)
local Fonts = require(parent4.App.Style.Fonts)

local v = {
	size = UDim2.fromScale(1, 1),
	faceGroupCount = 3,
	maxBadgeDisplayNumber = 99,
	styleProps = {},
	showEmphasisBorder = false,
}

local v2 = {
	containerGap = 6,
	faceGroupGap = -9,
	faceBorderWidth = 3,
	faceBorderRadius = 50,
	faceWidth = 24,
	faceHeight = 24,
	badgeBorderWidth = 3,
	badgeBorderRadius = 50,
	badgeSpacingLeading = 9,
	badgeSpacingTrailing = 9,
	badgeHeight = 24,
}

local function getAvatarImage(user: string): string -- 1 equivalent call inferred from this helper
	return string.format("rbxthumb://type=AvatarHeadShot&id=%s&w=150&h=150", tostring(user))
end

local function renderCornerStroke(props)
	return React.createElement(React.Fragment, nil, {
		Corner = React.createElement("UICorner", {
			CornerRadius = UDim.new(0, props.borderRadius),
		}),
		Stroke = React.createElement("UIStroke", {
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
			Color = props.borderColor.Color,
			Transparency = props.borderColor.Transparency,
			Thickness = props.borderWidth,
		}),
	})
end

local function renderEmphasisBorder(borderWidth: number, data, p, zIndex: number?)
	local theme = p.Theme
	local v = borderWidth - 1
	local v3 = (1 - borderWidth) / 2
	return React.createElement("Frame", {
		BackgroundTransparency = 1,
		Position = UDim2.new(0, v3, 0, v3),
		Size = UDim2.new(1, v, 1, v),
		ZIndex = zIndex,
	}, {
		renderCornerStroke({
			borderWidth = 1,
			borderColor = theme.ContextualPrimaryDefault,
			borderRadius = data.badgeBorderRadius,
		}),
	})
end

local function renderBadge(props, data, style)
	local text
	if props.usersCount > props.maxDisplayNumber then
		text = tostring(props.maxDisplayNumber) .. "+"
	else
		text = tostring(props.usersCount)
	end

	local theme = style.Theme
	local font = style.Font

	local badgeBackgroundColor = data.badgeBackgroundColor or theme.BackgroundUIDefault
	local badgeBorderWidth = data.badgeBorderWidth
	local badgeBorderColor = data.badgeBorderColor or style.Theme.BackgroundDefault
	local badgeBorderRadius = data.badgeBorderRadius
	local badgeSpacingLeading = data.badgeSpacingLeading
	local badgeSpacingTrailing = data.badgeSpacingTrailing
	local badgeHeight = data.badgeHeight
	local badgeContentColor = data.badgeContentColor or theme.TextMuted

	local badgeContainer = React.createElement("Frame", {
		LayoutOrder = props.layoutOrder,
		ZIndex = props.ZIndex,
		Size = UDim2.fromOffset(0, badgeHeight),
		BorderSizePixel = 0,
		BackgroundColor3 = badgeBackgroundColor.Color,
		BackgroundTransparency = badgeBackgroundColor.Transparency,
		AutomaticSize = Enum.AutomaticSize.X,
	}, {
		renderCornerStroke({
			borderWidth = badgeBorderWidth,
			borderColor = badgeBorderColor,
			borderRadius = badgeBorderRadius,
		}),
		SizeConstraint = React.createElement("UISizeConstraint", {
			MinSize = Vector2.new(badgeHeight, 0),
		}),
		Content = React.createElement("TextLabel", {
			Size = UDim2.fromScale(1, 1),
			BorderSizePixel = 0,
			Text = text,
			TextXAlignment = Enum.TextXAlignment.Center,
			TextYAlignment = Enum.TextYAlignment.Center,
			FontFace = normalizeFontFace(font.CaptionHeader.Font),
			TextSize = font.BaseSize * font.CaptionHeader.RelativeSize,
			TextColor3 = badgeContentColor.Color,
			TextTransparency = badgeContentColor.Transparency,
			BackgroundTransparency = 1,
			AutomaticSize = Enum.AutomaticSize.X,
			ZIndex = props.ZIndex + 1,
		}, {
			Padding = React.createElement("UIPadding", {
				PaddingLeft = UDim.new(0, badgeSpacingLeading),
				PaddingRight = UDim.new(0, badgeSpacingTrailing),
			}),
		}),
	})

	return React.createElement("Frame", {
		LayoutOrder = props.layoutOrder,
		ZIndex = props.ZIndex,
		Size = UDim2.fromOffset(0, badgeHeight),
		BorderSizePixel = 0,
		BackgroundColor3 = badgeBackgroundColor.Color,
		BackgroundTransparency = 1,
		AutomaticSize = Enum.AutomaticSize.X,
	}, {
		BadgeContainer = badgeContainer,
		emphasisBorder = if props.showEmphasisBorder
			then renderEmphasisBorder(badgeBorderWidth, data, style, props.ZIndex + 1)
			else nil,
	})
end

local function renderFaceImage(props, data, style)
	local faceBackgroundColor = data.faceBackgroundColor or style.Theme.TextDefault
	local faceBorderWidth = data.faceBorderWidth
	local faceBorderColor = data.faceBorderColor or style.Theme.BackgroundDefault
	local faceBorderRadius = data.faceBorderRadius
	local faceWidth = data.faceWidth
	local faceHeight = data.faceHeight
	return React.createElement(Label, {
		LayoutOrder = props.layoutOrder,
		ZIndex = props.ZIndex,
		Size = UDim2.fromOffset(faceWidth, faceHeight),
		Image = getAvatarImage(props.user), -- inferred equivalent call
		BackgroundColor3 = faceBackgroundColor.Color,
		BackgroundTransparency = faceBackgroundColor.Transparency,
		BorderSizePixel = 0,
	}, {
		renderCornerStroke({
			borderWidth = faceBorderWidth,
			borderColor = faceBorderColor,
			borderRadius = faceBorderRadius,
		}),
		emphasisBorder = if props.showEmphasisBorder
			then renderEmphasisBorder(faceBorderWidth, data, style, props.ZIndex + 1)
			else nil,
	})
end

local function renderFaces(props, data, style, p: number, flag: boolean, faceGroupCount: number)
	local users = props.users
	local faceGroupGap = data.faceGroupGap
	local badgeBorderWidth = data.badgeBorderWidth
	local faceBorderWidth = data.faceBorderWidth
	local maxBorderWidth = math.max(badgeBorderWidth, faceBorderWidth)

	local faceImages = {
		ListLayout = React.createElement("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			SortOrder = Enum.SortOrder.LayoutOrder,
			Padding = UDim.new(0, faceGroupGap),
		}),
		Padding = React.createElement("UIPadding", {
			PaddingLeft = UDim.new(0, badgeBorderWidth),
			PaddingTop = UDim.new(0, maxBorderWidth),
			PaddingRight = UDim.new(0, faceBorderWidth),
			PaddingBottom = UDim.new(0, maxBorderWidth),
		}),
		Badge = if flag
			then renderBadge({
				usersCount = #users,
				layoutOrder = 0,
				ZIndex = p + 1,
				maxDisplayNumber = props.maxBadgeDisplayNumber,
				showEmphasisBorder = props.showEmphasisBorder,
			}, data, style)
			else nil,
	}

	for i = 1, math.min(faceGroupCount, #users) do
		faceImages["Face_" .. i] = renderFaceImage({
			user = users[i],
			layoutOrder = i,
			ZIndex = p - i,
			showEmphasisBorder = props.showEmphasisBorder,
		}, data, style)
	end

	return React.createElement("Frame", {
		AutomaticSize = Enum.AutomaticSize.XY,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
	}, faceImages)
end

local function CoPlayFooter(p)
	local joined = Cryo.Dictionary.join(v, p)
	if not UIBloxConfig.fixCoplayFooterConditionalHooks and (not joined.users or #joined.users == 0) then
		return nil
	end

	local style = useStyle()
	local state, setState = React.useBinding(Vector2.new(0, 0))
	local joined2 = Cryo.Dictionary.join(v2, joined.styleProps)

	local result
	if UIBloxConfig.fixCoplayFooterConditionalHooks then
		result = React.useCallback(function(guiObject)
			setState(guiObject.AbsoluteSize)
		end, { setState })

		if not joined.users or #joined.users == 0 then
			return nil
		end
	end

	local containerGap = joined2.containerGap
	local labelContentColor = joined2.labelContentColor or style.Theme.TextMuted

	local faceGroupCount = joined.faceGroupCount
	local flag = #joined.users > faceGroupCount + 1
	if not flag then
		faceGroupCount += 1
	end

	local v3 = faceGroupCount + 1

	if not UIBloxConfig.fixCoplayFooterConditionalHooks then
		result = React.useCallback(function(guiObject)
			setState(guiObject.AbsoluteSize)
		end, { setState })
	end

	return React.createElement("Frame", {
		Size = joined.size,
		Position = joined.position,
		AnchorPoint = joined.anchorPoint,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		LayoutOrder = joined.layoutOrder,
	}, {
		ListLayout = React.createElement("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			Padding = UDim.new(0, containerGap),
		}),
		FacesFrame = React.createElement("Frame", {
			LayoutOrder = 1,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			AutomaticSize = Enum.AutomaticSize.XY,
			[React.Change.AbsoluteSize] = result,
		}, {
			Faces = renderFaces(joined, joined2, style, v3, flag, faceGroupCount),
		}),
		LabelFrame = if joined.labelText
			then React.createElement("Frame", {
				LayoutOrder = 2,
				Size = state:map(function(vector2: Vector2)
					return UDim2.new(1, -vector2.X - containerGap, 1, 0)
				end),
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
			}, {
				Label = React.createElement(GenericTextLabel, {
					Size = UDim2.fromScale(1, 1),
					Text = joined.labelText,
					TextXAlignment = Enum.TextXAlignment.Left,
					TextYAlignment = Enum.TextYAlignment.Center,
					TextTruncate = Enum.TextTruncate.AtEnd,
					TextWrapped = false,
					fontStyle = joined2.fontStyle or style.Font.CaptionBody,
					colorStyle = labelContentColor,
				}),
			})
			else nil,
	})
end

return CoPlayFooter