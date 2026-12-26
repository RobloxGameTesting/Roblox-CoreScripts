local CorePackages = game:GetService("CorePackages")

local InGameMenuDependencies = require(CorePackages.Packages.InGameMenuDependencies)
local Otter = InGameMenuDependencies.Otter
local Roact = InGameMenuDependencies.Roact
local RoactRodux = InGameMenuDependencies.RoactRodux
local UIBlox = InGameMenuDependencies.UIBlox

local withFoundationOrUIBloxStyle = require(CorePackages.Workspace.Packages.CoreGuiCommon).withFoundationOrUIBloxStyle
local ImageSetLabel = UIBlox.Core.ImageSet.ImageSetLabel
local Foundation = require(CorePackages.Packages.Foundation)
local Icon = Foundation.Icon
local IconSize = Foundation.Enums.IconSize
local SharedFlags = require(CorePackages.Workspace.Packages.SharedFlags)
local FFlagCoreUiMigrateUIBloxToFoundation = SharedFlags.FFlagCoreUiMigrateUIBloxToFoundation

local fn = if FFlagCoreUiMigrateUIBloxToFoundation
	then Foundation.UNSTABLE.withCursorMigration
	else UIBlox.App.SelectionImage.withSelectionCursorProvider

local v =
	if FFlagCoreUiMigrateUIBloxToFoundation then Foundation.Enums.CursorType else UIBlox.App.SelectionImage.CursorKind

local Package = script.Parent.Parent

local SetCurrentPage = require(Package.Actions.SetCurrentPage)

local Pages = require(script.Parent.Pages)
local ThemedTextLabel = require(script.Parent.ThemedTextLabel)
local Divider = require(script.Parent.Divider)

local withLocalization = require(Package.Localization.withLocalization)

local divideTransparency = require(Package.Utility.divideTransparency)

local SendAnalytics = require(Package.Utility.SendAnalytics)
local Constants = require(Package.Resources.Constants)

local NavigationButton = Roact.PureComponent:extend("NavigationButton")

function NavigationButton:init(p)
	local fillProgress = if p.selected then 1 else 0
	local binding, fn = Roact.createBinding(fillProgress)

	self.fillSize = binding:map(function(xScale)
		return UDim2.new(xScale, 0, 1, 0)
	end)

	self.hoverTransparency, self.setHoverTransparency = Roact.createBinding(0)

	self.motor = Otter.createGroupMotor({
		fillProgress = fillProgress,
		hoverTransparency = 0,
	})

	self.motor:onStep(function(p)
		fn(p.fillProgress)
		self.setHoverTransparency(p.hoverTransparency)
	end)

	self:setState({ hovering = false, pressing = false })
end

function NavigationButton:renderWithSelectionCursor(callback)
	local props = self.props

	return withLocalization({ text = props.text })(function(p)
		return withFoundationOrUIBloxStyle(function(p)
			return {
				Theme = {
					BackgroundOnPress = {
						Color = p.Color.State.Press.Color3,
						Transparency = p.Color.State.Press.Transparency,
					},
					BackgroundOnHover = {
						Color = p.Color.State.Hover.Color3,
						Transparency = p.Color.State.Hover.Transparency,
					},
					IconEmphasis = {
						Color = p.Color.Content.Emphasis.Color3,
						Transparency = p.Color.Content.Emphasis.Transparency,
					},
					TextEmphasis = {
						Color = p.Color.Content.Emphasis.Color3,
						Transparency = p.Color.Content.Emphasis.Transparency,
					},
					BackgroundMuted = {
						Color = p.Color.Surface.Surface_200.Color3,
						Transparency = p.Color.Surface.Surface_200.Transparency,
					},
				},
			}
		end, function(p2)
			local v2 = self.state.pressing and not props.selected
			local v3 = {
				Transparency = 1,
				Color = Color3.new(1, 1, 1),
			}

			if self.state.pressing then
				v3 = p2.Theme.BackgroundOnPress
			elseif self.state.hovering then
				v3 = p2.Theme.BackgroundOnHover
			end

			return Roact.createElement("TextButton", {
				AutoButtonColor = false,
				BackgroundTransparency = v3.Transparency,
				BackgroundColor3 = v3.Color,
				BorderSizePixel = 0,
				LayoutOrder = props.LayoutOrder,
				Size = UDim2.new(1, 0, 0, 70),
				Text = "",
				SelectionImageObject = callback(v.Square),
				[Roact.Event.Activated] = props.onActivated,
				[Roact.Ref] = props.LayoutOrder == 1 and props.mainPageFirstButtonRef or nil,
				[Roact.Event.MouseEnter] = function()
					self:setState({ hovering = true })
				end,
				[Roact.Event.MouseLeave] = function()
					self:setState({ hovering = false, pressing = false })
				end,
				[Roact.Event.InputBegan] = function(_, input)
					if
						input.UserInputType == Enum.UserInputType.MouseButton1
						or input.UserInputType == Enum.UserInputType.Touch
					then
						self:setState({ pressing = true })
					end
				end,
				[Roact.Event.InputEnded] = function(_, input)
					if
						input.UserInputType == Enum.UserInputType.MouseButton1
						or input.UserInputType == Enum.UserInputType.Touch
					then
						self:setState({ pressing = false })
					end
				end,
			}, {
				ContentContainer = Roact.createElement("Frame", {
					Size = UDim2.new(1, 0, 1, 0),
					Position = UDim2.new(0.5, 0, 0.5, 0),
					AnchorPoint = Vector2.new(0.5, 0.5),
					ZIndex = 3,
					BackgroundTransparency = 1,
				}, {
					Icon = if FFlagCoreUiMigrateUIBloxToFoundation
						then Roact.createElement(Icon, {
							AnchorPoint = Vector2.new(0, 0.5),
							name = props.icon,
							size = IconSize.Medium,
							style = {
								Color3 = p2.Theme.IconEmphasis.Color,
								Transparency = divideTransparency(
									p2.Theme.IconEmphasis.Transparency,
									if v2 then 2 else 1
								),
							},
							Position = UDim2.new(0, 28, 0.5, 0),
							ZIndex = 3,
						})
						else Roact.createElement(ImageSetLabel, {
							AnchorPoint = Vector2.new(0, 0.5),
							BackgroundTransparency = 1,
							Image = props.icon,
							ImageColor3 = p2.Theme.IconEmphasis.Color,
							ImageTransparency = divideTransparency(
								p2.Theme.IconEmphasis.Transparency,
								if v2 then 2 else 1
							),
							Position = UDim2.new(0, 28, 0.5, 0),
							Size = UDim2.new(0, 36, 0, 36),
							ZIndex = 3,
						}),
					Text = Roact.createElement(ThemedTextLabel, {
						fontKey = "Header1",
						themeKey = "TextEmphasis",

						AnchorPoint = Vector2.new(0, 0.5),
						Position = UDim2.new(0, 80, 0.5, 0),
						Size = UDim2.new(1, -104, 1, 0),
						Text = p.text,
						TextTransparency = divideTransparency(
							p2.Theme.TextEmphasis.Transparency,
							if v2 then 2 else 1
						),
						TextXAlignment = Enum.TextXAlignment.Left,
						ZIndex = 3,
					}),
				}),
				SelectedFill = Roact.createElement("Frame", {
					BorderSizePixel = 0,
					Size = self.fillSize,
					BackgroundColor3 = p2.Theme.BackgroundMuted.Color,
					ZIndex = 2,
				}),
			})
		end)
	end)
end

function NavigationButton:render()
	return fn(function(callback)
		return self:renderWithSelectionCursor(callback)
	end)
end

function NavigationButton:didUpdate()
	self.motor:setGoal({
		fillProgress = Otter.spring(if self.props.selected then 1 else 0, { frequency = 2.5 }),
		hoverTransparency = Otter.spring(if self.state.hovering then 1 else 0, { frequency = 5 }),
	})
end

local function PageNavigation(props)
	local children = {
		Layout = Roact.createElement("UIListLayout", {
			SortOrder = Enum.SortOrder.LayoutOrder,
			HorizontalAlignment = Enum.HorizontalAlignment.Right,
		}),
	}

	local len = #Pages.pagesByIndex

	local layoutOrder = 1
	for i, page in ipairs(Pages.pagesByIndex) do
		if page.parentPage == Constants.MainPagePageKey then
			children["Page" .. page.key] = Roact.createElement(NavigationButton, {
				icon = page.icon,
				LayoutOrder = layoutOrder,
				selected = props.currentPage == page.key,
				text = page.title,
				onActivated = function()
					props.setCurrentPage(page.key)
				end,
				mainPageFirstButtonRef = layoutOrder == 1 and props.mainPageFirstButtonRef or nil,
			})

			layoutOrder += 1

			if i < len then
				children["Divider" .. layoutOrder] = Roact.createElement(Divider, {
					LayoutOrder = layoutOrder,
					Size = UDim2.new(1, -24, 0, 1),
				})

				layoutOrder += 1
			end
		end
	end

	return Roact.createElement("Frame", {
		BackgroundTransparency = 1,
		Position = props.Position,

		Size = UDim2.new(1, -Constants.Zone.ContentOffset, 0, len * 70 + (len - 1)),
	}, children)
end

return RoactRodux.UNSTABLE_connect2(function(p, _)
	return { currentPage = p.menuPage }
end, function(callback)
	return {
		setCurrentPage = function(currentPage)
			callback(SetCurrentPage(currentPage))
			SendAnalytics("open_" .. currentPage .. "_tab", Constants.AnalyticsMenuActionName, {})
		end,
	}
end)(PageNavigation)