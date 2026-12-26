local CorePackages = game:GetService("CorePackages")
local TextService = game:GetService("TextService")
local Roact = require(CorePackages.Packages.Roact)

local Constants = require(script.Parent.Parent.Constants)
local FrameHeight = Constants.TabRowFormatting.FrameHeight
local TabDropDownWidth = Constants.TabRowFormatting.TabDropDownWidth
local TabOverlapThreshold = Constants.TabRowFormatting.TabOverlapThreshold

local frameHeight = Constants.UtilityBarFormatting.FrameHeight
local SmallFrameHeight = Constants.UtilityBarFormatting.SmallFrameHeight
local SmallUtilPadding = Constants.UtilityBarFormatting.SmallUtilPadding
local ClientServerButtonWidth = Constants.UtilityBarFormatting.ClientServerButtonWidth
local ClientServerDropDownWidth = Constants.UtilityBarFormatting.ClientServerDropDownWidth

local MainRowPadding = Constants.GeneralFormatting.MainRowPadding

local parent = script.Parent
local ClientServerButton = require(parent.ClientServerButton)
local CheckboxContainer = require(parent.CheckboxContainer)
local TabRowContainer = require(parent.TabRowContainer)
local SearchBar = require(parent.SearchBar)
local GetFFlagVoiceDebugConsoleV2 = require(parent.VoiceDebug.GetFFlagVoiceDebugConsoleV2)

local UtilAndTab = Roact.Component:extend("UtilAndTab")

function UtilAndTab:init()
	local tabList = self.props.tabList
	local totalTabWidth = 0
	local totalTabCount = 0

	for text, _ in pairs(tabList) do
		local textSize = TextService:GetTextSize(
			text,
			Constants.DefaultFontSize.TabBar,
			Constants.Font.TabBar,
			Vector2.new(0, 0)
		)
		totalTabWidth += textSize.X
		totalTabCount += 1
	end

	function self.showSearchBar()
		self:setState({ activeSearchTerm = true })
	end

	function self.cancelInput(_, input)
		if
			input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch and input.UserInputState == Enum.UserInputState.End
		then
			if self.searchRef.current then
				self.searchRef.current.Text = ""
			end

			local onSearchTermChanged = self.props.onSearchTermChanged
			if onSearchTermChanged then
				onSearchTermChanged("")
			end

			self:setState({ activeSearchTerm = false })
		end
	end

	function self.focusLost(p, flag, _)
		if flag then
			local text = p.text
			local onSearchTermChanged = self.props.onSearchTermChanged
			if onSearchTermChanged then
				onSearchTermChanged(text)
			end
			local activeSearchTerm = text ~= ""
			if self.state.activeSearchTerm ~= activeSearchTerm then
				self:setState({ activeSearchTerm = activeSearchTerm })
			end
		end
	end

	self.state = {
		totalTabWidth = totalTabWidth,
		totalTabCount = totalTabCount,
		activeSearchTerm = false,
	}

	self.utilRef = Roact.createRef()
	self.searchRef = Roact.createRef()
end

function UtilAndTab:render()
	local windowWidth = self.props.windowWidth
	local formFactor = self.props.formFactor
	local tabList = self.props.tabList
	local orderedCheckboxState = self.props.orderedCheckboxState
	local layoutOrder = self.props.layoutOrder
	local isClientView = self.props.isClientView
	local searchTerm = self.props.searchTerm
	local hideSearch = GetFFlagVoiceDebugConsoleV2() and self.props.hideSearch

	local onClientButton = self.props.onClientButton
	local onServerButton = self.props.onServerButton
	local onCheckboxChanged = self.props.onCheckboxChanged
	local onSearchTermChanged = self.props.onSearchTermChanged

	local totalTabWidth = self.state.totalTabWidth
	local totalTabCount = self.state.totalTabCount
	local activeSearchTerm = self.state.activeSearchTerm

	local ratio = (windowWidth - totalTabWidth) / totalTabCount

	local useDropDown = ratio < TabOverlapThreshold and windowWidth > 0

	local frameHeight2 = formFactor == Constants.FormFactor.Small and SmallFrameHeight or frameHeight
	local v = if formFactor == Constants.FormFactor.Small then 6 else 7
	local v2 = self.props[Roact.Children] and math.ceil(#self.props[Roact.Children] / 5) or 1

	local buttons = Roact.createElement("Frame", {
		Position = UDim2.new(1, -v * ClientServerButtonWidth - MainRowPadding, 0, 0),
		Size = UDim2.new(0, 5 * ClientServerButtonWidth, 0, frameHeight2 * v2),
		BackgroundTransparency = 1,
	}, {
		Layout = Roact.createElement("UIGridLayout", {
			CellPadding = UDim2.new(0, MainRowPadding, 0, 0),
			CellSize = UDim2.new(0, ClientServerButtonWidth, 0, frameHeight2),
			SortOrder = Enum.SortOrder.LayoutOrder,
			HorizontalAlignment = Enum.HorizontalAlignment.Right,
			VerticalAlignment = Enum.VerticalAlignment.Top, FillDirectionMaxCells = 5,
		}),
		unpack(self.props[Roact.Children] or {}),
	})

	if formFactor == Constants.FormFactor.Small or useDropDown then
		local yOffset = SmallFrameHeight * v2 + SmallUtilPadding
		if activeSearchTerm then
			yOffset = yOffset + SmallFrameHeight + SmallUtilPadding
		end

		local v3 = onClientButton and onServerButton

		local frameWidth = windowWidth - SmallFrameHeight - TabDropDownWidth

		if v3 then
			frameWidth -= ClientServerDropDownWidth
		end

		local x = TextService:GetTextSize(
			"Cancel",
			Constants.DefaultFontSize.UtilBar,
			Constants.Font.UtilBar,
			Vector2.new(0, 0)
		).X

		x += 12

		return Roact.createElement("Frame", {
			Size = UDim2.new(1, 0, 0, yOffset),
			BackgroundTransparency = 1,
			LayoutOrder = layoutOrder,
			[Roact.Ref] = self.props.refForParent,
		}, {
			MainFrame = Roact.createElement("Frame", {
				Size = UDim2.new(1, 0, 0, SmallFrameHeight),
				BackgroundTransparency = 1,
				[Roact.Ref] = self.utilRef,
			}, {
				MainRow = Roact.createElement("Frame", {
					Size = UDim2.new(1, 0, 1, 0),
					BackgroundTransparency = 1,
				}, {
					UIListLayout = Roact.createElement("UIListLayout", {
						HorizontalAlignment = Enum.HorizontalAlignment.Left,
						SortOrder = Enum.SortOrder.LayoutOrder,
						VerticalAlignment = Enum.VerticalAlignment.Top,
						FillDirection = Enum.FillDirection.Horizontal,
						Padding = UDim.new(0, SmallUtilPadding),
					}),

					Tabs = Roact.createElement(TabRowContainer, {
						tabList = tabList,
						windowWidth = windowWidth,
						frameHeight = SmallFrameHeight,
						formFactor = formFactor,
						layoutOrder = 1,
					}),

					ClientServerButton = v3 and Roact.createElement(ClientServerButton, {
						frameHeight = SmallFrameHeight,
						formFactor = formFactor,
						useDropDown = useDropDown,
						isClientView = isClientView,
						layoutOrder = 2,
						onClientButton = onClientButton,
						onServerButton = onServerButton,
					}),

					FilterCheckboxes = onCheckboxChanged and Roact.createElement(CheckboxContainer, {
						orderedCheckboxState = orderedCheckboxState,
						frameWidth = frameWidth,
						frameHeight = SmallFrameHeight,
						pos = UDim2.new(0, 2 * ClientServerButtonWidth + MainRowPadding, 0, 0),
						layoutOrder = 3,
						onCheckboxChanged = onCheckboxChanged,
					}),
				}),

				SearchButton = not hideSearch and Roact.createElement("ImageButton", {
					Size = UDim2.new(0, SmallFrameHeight, 0, SmallFrameHeight),
					Position = UDim2.new(1, -SmallFrameHeight, 0, 0),
					BackgroundTransparency = 1,
					Image = Constants.Image.Search,
					Visible = not activeSearchTerm,

					[Roact.Event.Activated] = self.showSearchBar,
				}),
				Buttons = buttons,
				ExtraContent = if GetFFlagVoiceDebugConsoleV2() then self.props.extraContent else nil,
			}),

			SearchBarFrame = Roact.createElement("Frame", {
				Size = UDim2.new(1, 0, 0, SmallFrameHeight),
				Position = UDim2.new(0, 0, 0, (SmallFrameHeight + SmallUtilPadding) * v2),
				Visible = activeSearchTerm,
				BorderSizePixel = 0,
				BackgroundTransparency = 1,
			}, {
				SearchBar = Roact.createElement(SearchBar, {
					size = UDim2.new(1, -x, 0, SmallFrameHeight),
					searchTerm = searchTerm,
					showClear = activeSearchTerm,
					textSize = Constants.DefaultFontSize.Search,
					font = Constants.Font.Search,
					frameHeight = SmallFrameHeight,
					refForParent = self.searchRef,
					cancelInput = self.cancelInput,
					focusLost = self.focusLost,
				}),

				CancelButton = Roact.createElement("TextButton", {
					Size = UDim2.new(0, x, 1, 0),
					Position = UDim2.new(1, -x, 0, 0),
					Text = "Cancel",
					TextSize = Constants.DefaultFontSize.UtilBar,
					TextColor3 = Constants.Color.Text,
					Font = Constants.Font.UtilBar,
					BorderSizePixel = 0,
					BackgroundTransparency = 1,

					[Roact.Event.Activated] = self.cancelInput,
				}),
			}),
		})
	end
	local v3 = onClientButton and onServerButton

	local frameWidth = windowWidth - SmallUtilPadding * 3 - 3 * ClientServerButtonWidth

	if v3 then
		frameWidth -= ClientServerButtonWidth
	end

	return Roact.createElement("Frame", {
		Size = UDim2.new(1, 0, 0, FrameHeight + frameHeight * v2 + MainRowPadding),
		BackgroundTransparency = 1,
		LayoutOrder = layoutOrder,
		[Roact.Ref] = self.props.refForParent,
	}, {
		Tabs = Roact.createElement(TabRowContainer, {
			tabList = tabList,
			windowWidth = windowWidth,
			frameHeight = FrameHeight,
			formFactor = formFactor,
		}),

		UtilBar = Roact.createElement("Frame", {
			Position = UDim2.new(0, 4, 0, FrameHeight + MainRowPadding),
			Size = UDim2.new(1, -8, 0, frameHeight),
			BackgroundTransparency = 1,

			[Roact.Ref] = self.utilRef,
		}, {
			MainRow = Roact.createElement("Frame", {
				Size = UDim2.new(1, 0, 1, 0),
				BackgroundTransparency = 1,
			}, {
				UIListLayout = Roact.createElement("UIListLayout", {
					HorizontalAlignment = Enum.HorizontalAlignment.Left,
					SortOrder = Enum.SortOrder.LayoutOrder,
					VerticalAlignment = Enum.VerticalAlignment.Top,
					FillDirection = Enum.FillDirection.Horizontal,
					Padding = UDim.new(0, SmallUtilPadding),
				}),

				ClientServerButton = v3 and Roact.createElement(ClientServerButton, {
					formFactor = formFactor,
					isClientView = isClientView,
					onClientButton = onClientButton,
					onServerButton = onServerButton,
				}),

				FilterCheckboxes = onCheckboxChanged and Roact.createElement(CheckboxContainer, {
					orderedCheckboxState = orderedCheckboxState,
					frameWidth = frameWidth,
					frameHeight = frameHeight,
					pos = UDim2.new(0, 2 * ClientServerButtonWidth + MainRowPadding, 0, 0),
					onCheckboxChanged = onCheckboxChanged,
				}),
			}),

			SearchBar = onSearchTermChanged and Roact.createElement(SearchBar, {
				size = UDim2.new(0, 2 * ClientServerButtonWidth, 0, frameHeight),
				pos = UDim2.new(1, -2 * ClientServerButtonWidth, 0, 0),
				searchTerm = searchTerm,
				showClear = activeSearchTerm,
				textSize = Constants.DefaultFontSize.Search,
				font = Constants.Font.Search,
				frameHeight = Constants.UtilityBarFormatting.FrameHeight,

				refForParent = self.searchRef,
				cancelInput = self.cancelInput,
				focusLost = self.focusLost,
			}),

			Buttons = buttons,
			ExtraContent = if GetFFlagVoiceDebugConsoleV2() then self.props.extraContent else nil,
		}),
	})
end

return UtilAndTab