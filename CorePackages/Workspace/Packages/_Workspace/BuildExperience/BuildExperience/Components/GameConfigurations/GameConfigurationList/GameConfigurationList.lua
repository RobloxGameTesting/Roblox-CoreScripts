local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)

local FFlagBuildExperienceConfigurationRowTelemetry = require(BuildExperience.Flags.FFlagBuildExperienceConfigurationRowTelemetry)
local FFlagBuildExperienceSuggestedContentRating = require(BuildExperience.Flags.FFlagBuildExperienceSuggestedContentRating)

local Icon = Foundation.Icon
local List = Foundation.List
local Text = Foundation.Text
local View = Foundation.View

local IconSize = Foundation.Enums.IconSize
local InputSize = Foundation.Enums.InputSize

local function GameConfigurationListItem(props)
	local row = props.row
	local isDisabled = row.isDisabled == true
	local onActivated = row.onActivated
	local onRowActivated = if FFlagBuildExperienceConfigurationRowTelemetry then props.onRowActivated else nil
	local id = row.id
	local callback = React.useCallback(
		function()
			if FFlagBuildExperienceConfigurationRowTelemetry and onRowActivated ~= nil then
				onRowActivated(id)
			end
			if onActivated ~= nil then
				onActivated()
			end
		end,
		{
			onActivated,
			onRowActivated,
			if FFlagBuildExperienceConfigurationRowTelemetry then id else nil,
		}
	)
	local trailing
	if row.trailingIcon then
		trailing = React.createElement(Icon, {
			name = row.trailingIcon,
			size = IconSize.Large,
			tag = "auto-xy content-default",
			testId = `{props.testId}-trailing-icon`,
		})
	end

	local element = React.createElement(List.Item, {
		LayoutOrder = props.LayoutOrder,
		title = row.title,
		description = row.description,
		trailing = trailing,
		onActivated = if onActivated ~= nil and not isDisabled then callback else nil,
		testId = props.testId,
	})

	if isDisabled then
		return React.createElement("CanvasGroup", {
			LayoutOrder = props.LayoutOrder,
			BackgroundTransparency = 1,
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			GroupTransparency = 0.5,
		}, { Item = element })
	end

	return element
end

local function GameConfigurationList(props)
	local testId = props.testId or "game-configuration-list"
	local children = React.useMemo(
		function()
			local children = {}
			for layoutOrder, row in props.rows do
				children[row.id] = React.createElement(GameConfigurationListItem, {
					LayoutOrder = layoutOrder,
					row = row,
					onRowActivated = if FFlagBuildExperienceConfigurationRowTelemetry then props.onRowActivated else nil,

					testId = `{testId}-row-{row.id}`,
				})
			end
			return children
		end,
		{
			props.rows,
			testId,
			if FFlagBuildExperienceConfigurationRowTelemetry then props.onRowActivated else nil,
		}
	)

	return React.createElement(View, {
		LayoutOrder = props.layoutOrder,
		tag = "col gap-medium size-full-0 auto-y",
		testId = testId,
	}, {
		Header = React.createElement(
			View,
			{ LayoutOrder = 1, tag = "col gap-xsmall size-full-0 auto-y" },
			{
				Title = React.createElement(Text, {
					LayoutOrder = 1,
					Text = props.title,
					tag = "size-full-0 auto-y text-title-large text-align-x-left content-default",
					testId = `{testId}-title`,
				}),
				Body = if props.body
					then React.createElement(Text, {
						LayoutOrder = 2,
						Text = props.body,
						tag = "size-full-0 auto-y text-body-small text-wrap text-align-x-left content-default",
						testId = `{testId}-body`,
					})
					else nil,
			}
		),

		BeforeRows = if FFlagBuildExperienceSuggestedContentRating then props.beforeRows else nil,
		Rows = React.createElement(List.Root, {
			LayoutOrder = if FFlagBuildExperienceSuggestedContentRating and props.beforeRows ~= nil then 3 else 2,
			hasDivider = { hasDivider = true, isInset = false },
			isContained = true,

			size = InputSize.Medium,
		}, children),
	})
end

return GameConfigurationList