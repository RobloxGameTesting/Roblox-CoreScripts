local CorePackages = game:GetService("CorePackages")

local InGameMenuDependencies = require(CorePackages.Packages.InGameMenuDependencies)
local Roact = InGameMenuDependencies.Roact
local t = InGameMenuDependencies.t

local withFoundationOrUIBloxStyle = require(CorePackages.Workspace.Packages.CoreGuiCommon).withFoundationOrUIBloxStyle

local Package = script.Parent.Parent

local Assets = require(Package.Resources.Assets)

local GlobalConfig = require(Package.GlobalConfig)

local strictInterface = t.strictInterface({
	Size = t.optional(t.UDim2),
	AnchorPoint = t.optional(t.UDim2),
	CanvasSize = t.optional(t.UDim2),
	Position = t.optional(t.UDim2),
	[Roact.Children] = t.optional(t.table),
})

local function PaddedScrollFrame(scrollingFrame)
	if GlobalConfig.propValidation then
		assert(strictInterface(scrollingFrame))
	end
	return withFoundationOrUIBloxStyle(function(p)
		return {
			Theme = {
				UIEmphasis = {
					Color = p.Color.Shift.Shift_400.Color3,
					Transparency = p.Color.Shift.Shift_400.Transparency,
				},
			},
		}
	end, function(p)
		return Roact.createElement("ScrollingFrame", {
			BackgroundTransparency = 1,
			BorderSizePixel = 0,

			ScrollBarImageColor3 = p.Theme.UIEmphasis.Color,
			ScrollBarImageTransparency = p.Theme.UIEmphasis.Transparency,

			BottomImage = Assets.Images.ScrollBottom,
			MidImage = Assets.Images.ScrollMid,
			TopImage = Assets.Images.ScrollTop,
			ClipsDescendants = false,
			ScrollBarThickness = 12,

			Size = scrollingFrame.Size,
			AnchorPoint = scrollingFrame.AnchorPoint,
			CanvasSize = scrollingFrame.CanvasSize,
			Position = scrollingFrame.Position,
		}, scrollingFrame[Roact.Children])
	end)
end

return PaddedScrollFrame