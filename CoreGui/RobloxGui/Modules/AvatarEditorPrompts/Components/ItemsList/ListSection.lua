local CorePackages = game:GetService("CorePackages")

local Cryo = require(CorePackages.Packages.Cryo)
local Roact = require(CorePackages.Packages.Roact)
local RoactGamepad = require(CorePackages.Packages.RoactGamepad)
local t = require(CorePackages.Packages.t)
local AvatarExperienceDeps = require(CorePackages.Packages.AvatarExperienceDeps)

local RoactFitComponents = AvatarExperienceDeps.RoactFitComponents

local ListEntry = require(script.Parent.ListEntry)

local ListSection = Roact.PureComponent:extend("ListSection")

ListSection.validateProps = t.strictInterface({
	headerText = t.string,
	items = t.array(t.string),
	layoutOrder = t.integer,
	isFirstSection = t.boolean,
	isLastSection = t.boolean,

	NextSelectionLeft = t.optional(t.table),
	NextSelectionRight = t.optional(t.table),
	NextSelectionUp = t.optional(t.table),
	NextSelectionDown = t.optional(t.table),
	forwardRef = t.table,
})

function ListSection:init()
	self.listRefCache = RoactGamepad.createRefCache()
end

function ListSection:render()
	local children = {}

	children[0] = Roact.createElement(RoactGamepad.Focusable[ListEntry], {
		text = self.props.headerText,
		hasBullet = false,
		layoutOrder = 0,
		positionChangedCallback = self.props.isFirstSection and self.firstEntryPositionChanged or nil,

		NextSelectionDown = #self.props.items > 0 and self.listRefCache[1] or nil,
		[Roact.Ref] = self.listRefCache[0],
	})

	for layoutOrder, text in ipairs(self.props.items) do
		local lastEntryPositionChanged
		if self.props.isLastSection and layoutOrder == #self.props.items then
			lastEntryPositionChanged = self.lastEntryPositionChanged
		end

		children[layoutOrder] = Roact.createElement(RoactGamepad.Focusable[ListEntry], {
			text = text,
			hasBullet = true,
			layoutOrder = layoutOrder,
			positionChangedCallback = lastEntryPositionChanged,
			NextSelectionUp = self.listRefCache[layoutOrder - 1],
			NextSelectionDown = layoutOrder ~= #self.props.items and self.listRefCache[layoutOrder + 1] or nil,
			[Roact.Ref] = self.listRefCache[layoutOrder],
		})
	end

	local forwardRef = self.props.forwardRef

	return Roact.createElement(RoactGamepad.Focusable[RoactFitComponents.FitFrameVertical], {
		width = UDim.new(1, 0),

		FillDirection = Enum.FillDirection.Vertical,
		VerticalAlignment = Enum.VerticalAlignment.Top,

		BackgroundTransparency = 1,
		LayoutOrder = self.props.layoutOrder,

		defaultChild = self.listRefCache[0],
		NextSelectionLeft = self.props.NextSelectionLeft,
		NextSelectionRight = self.props.NextSelectionRight,
		NextSelectionUp = self.props.NextSelectionUp,
		NextSelectionDown = self.props.NextSelectionDown,
		[Roact.Ref] = forwardRef,
	}, children)
end

return Roact.forwardRef(function(p, forwardRef)
	return Roact.createElement(
		ListSection,
		Cryo.Dictionary.join(p, { forwardRef = forwardRef })
	)
end)