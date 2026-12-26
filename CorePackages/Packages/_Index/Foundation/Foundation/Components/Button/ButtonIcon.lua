local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local BuilderIcons = require(parent.BuilderIcons)
local uiblox = BuilderIcons.Migration.uiblox

local React = require(parent.React)

local ButtonVariant = require(Foundation.Enums.ButtonVariant)

local InputSize = require(Foundation.Enums.InputSize)

local Image = require(Foundation.Components.Image)
local Text = require(Foundation.Components.Text)

local getIconScale = require(Foundation.Utility.getIconScale)

local iconMigrationUtils = require(Foundation.Utility.iconMigrationUtils)
local isMigrated = iconMigrationUtils.isMigrated
local isBuilderOrMigratedIcon = iconMigrationUtils.isBuilderOrMigratedIcon

local useButtonVariants = require(script.Parent.useButtonVariants)
local useTextSizeOffset = require(Foundation.Providers.Style.useTextSizeOffset)
local useTokens = require(Foundation.Providers.Style.useTokens)
local usePresentationContext = require(Foundation.Providers.Style.PresentationContext).usePresentationContext

local function ButtonIcon(props)
	local disabledTransparencyBinding = props.disabledTransparencyBinding
	local textTransparencyBinding = props.textTransparencyBinding

	local tokens = useTokens()
	local textSizeOffset = useTextSizeOffset()
	local iconScale, scale = getIconScale(props.icon, props.size)
	local presentationContext = usePresentationContext()
	local buttonVariants = useButtonVariants(
		tokens,
		props.size,
		props.variant,
		if presentationContext then presentationContext.colorNamespace else nil
	)

	if not props.icon then
		return nil
	end

	if isBuilderOrMigratedIcon(props.icon) then
		return React.createElement(Text, {
			Text = if isMigrated(props.icon) then uiblox[props.icon].name else props.icon,
			fontStyle = {
				Font = BuilderIcons.Font[if isMigrated(props.icon) then uiblox[props.icon].variant else BuilderIcons.IconVariant.Regular],
				FontSize = buttonVariants.icon.size.Y.Offset,
			},
			tag = "position-center-center anchor-center-center",
			Size = buttonVariants.icon.size,
			textStyle = React.joinBindings({
				disabledTransparencyBinding,
				textTransparencyBinding,
			}):map(function(list)
				local item = list[1]
				local item2 = list[2]
				return {
					Color3 = buttonVariants.content.style.Color3,
					Transparency = item2 + item,
				}
			end),
			testId = `{props.testId}--icon`,
		}, {
			UITextSizeConstraint = if textSizeOffset > 0
				then React.createElement("UITextSizeConstraint", {
					MaxTextSize = buttonVariants.icon.size.Y.Offset,
				})
				else nil,
		})
	end

	return React.createElement(Image, {
		tag = "position-center-center anchor-center-center",
		Image = props.icon,
		Size = if iconScale then UDim2.fromOffset(iconScale.X, iconScale.Y) else buttonVariants.icon.size,
		imageStyle = React.joinBindings({
			disabledTransparencyBinding,
			textTransparencyBinding,
		}):map(function(list)
			local item = list[1]
			local item2 = list[2]
			return {
				Color3 = buttonVariants.content.style.Color3,
				Transparency = item2 + item,
			}
		end),
		scale = scale,
		testId = `{props.testId}--icon`,
	})
end

return ButtonIcon