local Package = script.Parent.Parent
local dependencies = require(Package.dependencies)
local UserAgreementUtils = require(Package.UserAgreementUtils)
local Roact = dependencies.Roact
local UIBlox = dependencies.UIBlox
local Foundation = dependencies.Foundation
local Checkbox = Foundation.Checkbox
local Text = Foundation.Text
local Icon = Foundation.Icon
local Enums = Foundation.Enums
local normalizeFontFace = Foundation.Utility.normalizeFontFace

local withLocalization = dependencies.Localization.withLocalization
local withStyle = UIBlox.Core.Style.withStyle

local t = dependencies.t
local FitFrame = dependencies.FitFrame
local UserAgreementsListItem = require(script.Parent.UserAgreementsListItem)
local fFlagEnableModularizedUserAgreementsList = dependencies.SharedFlags.FFlagEnableModularizedUserAgreementsList
local getFFlagVngTOSRevisedEnabled = dependencies.SharedFlags.GetFFlagVngTOSRevisedEnabled
local defineFastFlag = game:DefineFastFlag("AgreementItemsOrderFixEnabled", false)

local _ = {
	REQUIRED = "REQUIRED",
	OPTIONAL = "OPTIONAL",
}

local UserAgreementsList = Roact.PureComponent:extend("UserAgreementsList")

UserAgreementsList.validateProps = t.strictInterface({
	LayoutOrder = t.optional(t.integer),
	agreements = t.array(t.strictInterface({
		id = t.string,
		agreementType = t.string,
		clientType = t.string,
		displayUrl = t.string,
		regulationType = t.string,

		agreementBodyText = t.optional(t.string),
	})),
	checkBoxStates = t.optional(t.map(t.string, t.boolean)),
	setCheckBoxStates = t.optional(t.callback),
	separateRequiredOptional = t.optional(t.boolean),
	margin = t.optional(t.strictInterface({
		top = t.integer,
		right = t.integer,
		bottom = t.integer,
		left = t.integer,
	})),
	verticalSpaceOffset = t.optional(t.integer),
	isAgreeAllChecked = t.optional(t.boolean),
	useScrollableFrame = t.optional(t.boolean),
	disableInnerScrolling = t.optional(t.boolean),
	useMutedCheckboxText = t.optional(t.boolean),
	useExternalLinkArrowForAgreementRows = t.optional(t.boolean),
	agreementTitleKeys = t.optional(t.map(t.string, t.string)),
	agreementTypeOrder = t.optional(t.map(t.string, t.integer)),
	listItemHeight = t.optional(t.integer),
	horizontalPadding = t.optional(t.integer),
	checkboxLabelGap = t.optional(t.integer),
	useLabelMediumSectionTitles = t.optional(t.boolean),
	useContrastUncheckedCheckbox = t.optional(t.boolean),
	useChevronArrow = t.optional(t.boolean),
	useBoldTitle = t.optional(t.boolean),
	requiredSectionEndRef = t.optional(t.union(t.table, t.callback)),
})

UserAgreementsList.defaultProps = { margin = FitFrame.Rect.square(0) }

function shouldCreateRowsForAgreementType(agreement, p): boolean
	local agreementType = agreement.agreementType
	local start = string.find(agreementType:lower(), "optional")

	if tostring(p) == tostring("REQUIRED") and not start or tostring(p) == tostring("OPTIONAL") and start then
		return true
	end

	return false
end

function updateTable(checkBoxStates, id, flag)
	local clone = table.clone(checkBoxStates)
	clone[id] = flag
	return clone
end

function sortAgreementsByType(agreements, agreementTypeOrder)
	local dict = {}
	for i, agreement in ipairs(agreements) do
		dict[agreement] = i
	end

	local clone = table.clone(agreements)
	table.sort(clone, function(a, b): boolean
		local v = agreementTypeOrder[a.agreementType] or math.huge
		local v2 = agreementTypeOrder[b.agreementType] or math.huge
		if v ~= v2 then
			return v < v2
		end
		return dict[a] < dict[b]
	end)
	return clone
end

local function createContrastStrokeCheckbox(props, isChecked, fn)
	local color3 = props.Color.Stroke.Default.Color3
	local background = props.Color.ActionSubEmphasis.Background
	return Roact.createElement("ImageButton", {
		Size = UDim2.fromOffset(props.Size.Size_600, props.Size.Size_600),
		BackgroundColor3 = if isChecked then background.Color3 else Color3.new(1, 1, 1),
		BackgroundTransparency = if isChecked then background.Transparency else 1,
		AutoButtonColor = false,
		BorderSizePixel = 0,
		[Roact.Event.Activated] = fn,
	}, {
		UICorner = Roact.createElement("UICorner", {
			CornerRadius = UDim.new(0, props.Radius.Small),
		}),
		UIStroke = Roact.createElement("UIStroke", {
			Color = if isChecked then background.Color3 else color3,
			Transparency = if isChecked then background.Transparency else 0.6,
			Thickness = 1,
		}),
		Check = if isChecked
			then Roact.createElement(Icon, {
				name = Enums.IconName.Check,
				size = Enums.IconSize.Small,
				style = props.Color.ActionSubEmphasis.Foreground,
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
			})
			else nil,
	})
end

function UserAgreementsList:getListItemsWithCheckBoxes(_, p, p2, tokens, checkBoxStates, setCheckBoxStates)
	local sortedAgreements = {}
	if self.props.agreementTypeOrder then
		sortedAgreements = sortAgreementsByType(self.props.agreements, self.props.agreementTypeOrder)
	else
		for _, agreement in pairs(self.props.agreements) do
			table.insert(sortedAgreements, agreement)
		end
	end
	local layoutOrder = p
	local horizontalPadding = self.props.horizontalPadding or tokens.Size.Size_600
	local checkboxLabelGap = self.props.checkboxLabelGap or tokens.Size.Size_400
	local listItemHeight = self.props.listItemHeight or 55
	local xOffset = horizontalPadding + tokens.Size.Size_600
	local xOffset2 = if self.props.listItemHeight then -tokens.Size.Size_600 else 0

	local sortedAgreements2 = {}
	local sortedAgreements3 = {}

	for _, sortedAgreement in ipairs(sortedAgreements) do
		local agreementType = sortedAgreement.agreementType
		if UserAgreementUtils.CheckAgreementTypeExists(agreementType) then
			table.insert(sortedAgreements2, sortedAgreement)
		else
			table.insert(sortedAgreements3, sortedAgreement)
		end
	end

	local sortedAgreements4 = { sortedAgreements2, sortedAgreements3 }
	local agreementTypeExists = { true, false }
	local children = {}
	for i, list in ipairs(sortedAgreements4) do
		for _, agreement in ipairs(list) do
			local agreementTypeExists2 = agreementTypeExists[i]
			local isChecked = checkBoxStates[agreement.id]
			if shouldCreateRowsForAgreementType(agreement, p2) then
				layoutOrder += 1

				children["Item." .. agreement.id] = Roact.createElement("Frame", {
					BackgroundTransparency = 1,
					AutomaticSize = Enum.AutomaticSize.Y,
					Size = UDim2.new(1, 0, 0, 0),
					LayoutOrder = layoutOrder,
				}, {
					Layout = Roact.createElement("UIListLayout", {
						FillDirection = Enum.FillDirection.Horizontal,
						SortOrder = Enum.SortOrder.LayoutOrder,
					}),

					CheckboxFrame = Roact.createElement(
						"Frame",
						{
							BackgroundTransparency = 1,
							Size = UDim2.new(0, xOffset, 1, 0),
							LayoutOrder = 0,
						},
						{
							Padding = Roact.createElement("UIPadding", {
								PaddingLeft = UDim.new(0, horizontalPadding),
								PaddingTop = UDim.new(0, if self.props.listItemHeight then 0 else tokens.Size.Size_300),
							}),
							Layout = if self.props.listItemHeight
								then Roact.createElement("UIListLayout", {
									VerticalAlignment = Enum.VerticalAlignment.Center,
								})
								else nil,

							Checkbox = if self.props.useContrastUncheckedCheckbox
								then createContrastStrokeCheckbox(tokens, isChecked, function()
									local flag = not isChecked

									local clone = updateTable(checkBoxStates, agreement.id, flag)

									setCheckBoxStates(clone, agreement.id, flag)
								end)
								else Roact.createElement(Checkbox, {
									Size = UDim2.new(1, 0, 1, 0),
									label = "",
									isChecked = isChecked,
									onActivated = function()
										local flag = not isChecked

										local clone = updateTable(checkBoxStates, agreement.id, flag)

										setCheckBoxStates(clone, agreement.id, flag)
									end,
								}),
						}
					),

					AgreementRow = Roact.createElement(UserAgreementsListItem, {
						LayoutOrder = layoutOrder,
						Size = if not getFFlagVngTOSRevisedEnabled()
							then UDim2.new(1, xOffset2, 0, listItemHeight)
							else nil,

						minHeight = if getFFlagVngTOSRevisedEnabled() then listItemHeight else nil,
						widthOffset = if getFFlagVngTOSRevisedEnabled() then xOffset2 else nil,
						agreement = agreement,
						agreementTitleKey = self.props.agreementTitleKeys
							and self.props.agreementTitleKeys[agreement.agreementType],
						agreementTypeExists = agreementTypeExists2,
						margin = FitFrame.Rect.quad(0, horizontalPadding, 0, checkboxLabelGap),
						hideLink = true,
						checkBoxPresent = true,
						useMutedText = self.props.useMutedCheckboxText,
						useExternalLinkArrow = self.props.useExternalLinkArrowForAgreementRows,
					}),
				})
			end
		end
	end
	return children
end

function getTableCount(listItems)
	local count = 0
	for _ in pairs(listItems) do
		count += 1
	end
	return count
end

function setLayoutOrder(listItems, value)
	assert(type(value) == "number", "Expected 'start' to be a number")

	local count = 0
	local listItems2 = {}
	for _, listItem in pairs(listItems) do
		for k in pairs(listItem.props) do
			if k == "LayoutOrder" then
				count += 1
				listItem.props.LayoutOrder = value + count
				table.insert(listItems2, listItem)
			end
		end
	end

	return listItems2
end

local function setLayoutOrderPreservingExistingOrder(listItems, layoutOrderPreservingExistingOrder: number)
	local listItems2 = {}
	for _, listItem in pairs(listItems) do
		if listItem.props and listItem.props.LayoutOrder ~= nil then
			table.insert(listItems2, listItem)
		end
	end
	table.sort(listItems2, function(a, b)
		return a.props.LayoutOrder < b.props.LayoutOrder
	end)
	for i, listItem in ipairs(listItems2) do
		listItem.props.LayoutOrder = layoutOrderPreservingExistingOrder + i
	end

	return listItems
end

function UserAgreementsList:getListItems(_)
	local margin = self.props.margin
	local agreements = self.props.agreements

	local agreements2 = {}
	local agreements3 = {}

	for _, agreement in ipairs(agreements) do
		local agreementType = agreement.agreementType
		if UserAgreementUtils.CheckAgreementTypeExists(agreementType) then
			table.insert(agreements2, agreement)
		else
			table.insert(agreements3, agreement)
		end
	end

	local agreements4 = { agreements2, agreements3 }
	local agreementTypeExists = { true, false }
	local layoutOrder = 0
	local children = {}
	for i, list in ipairs(agreements4) do
		for _, agreement in ipairs(list) do
			local agreementTypeExists2 = agreementTypeExists[i]

			layoutOrder += 1

			if defineFastFlag then
				local element = Roact.createElement(UserAgreementsListItem, {
					LayoutOrder = layoutOrder,
					Size = if not getFFlagVngTOSRevisedEnabled() then UDim2.new(1, 0, 0, 55) else nil,
					minHeight = if getFFlagVngTOSRevisedEnabled() then 55 else nil,
					agreement = agreement,
					agreementTypeExists = agreementTypeExists2,
					margin = FitFrame.Rect.quad(0, margin.right, 0, margin.left),
					useChevronArrow = self.props.useChevronArrow,
					useBoldTitle = self.props.useBoldTitle,
				})
				table.insert(children, element)
			else
				children["Item." .. agreement.id] = Roact.createElement(UserAgreementsListItem, {
					LayoutOrder = layoutOrder,
					Size = if not getFFlagVngTOSRevisedEnabled() then UDim2.new(1, 0, 0, 55) else nil,
					minHeight = if getFFlagVngTOSRevisedEnabled() then 55 else nil,
					agreement = agreement,
					agreementTypeExists = agreementTypeExists2,
					margin = FitFrame.Rect.quad(0, margin.right, 0, margin.left),
					useChevronArrow = self.props.useChevronArrow,
					useBoldTitle = self.props.useBoldTitle,
				})
			end
		end
	end
	return children
end

function UserAgreementsList:checkBoxPropsExist(): boolean
	return self.props.checkBoxStates ~= nil
		and self.props.setCheckBoxStates ~= nil
		and self.props.isAgreeAllChecked ~= nil
end

function UserAgreementsList:shouldReturnScrollableFrame()
	local useScrollableFrame = self.props.useScrollableFrame or false
	return fFlagEnableModularizedUserAgreementsList and useScrollableFrame
end

function UserAgreementsList:render()
	return withStyle(function(p)
		local theme = p.Theme
		local layoutOrder = self.props.LayoutOrder
		local margin = self.props.margin
		local listItems = self:getListItems(theme)

		if not self:shouldReturnScrollableFrame() then
			return Roact.createElement(FitFrame.FitFrameVertical, {
				LayoutOrder = layoutOrder,
				BackgroundTransparency = 1,
				width = UDim.new(1, 0),
				FillDirection = Enum.FillDirection.Vertical,
				HorizontalAlignment = Enum.HorizontalAlignment.Right,
				VerticalAlignment = Enum.VerticalAlignment.Center,
				margin = FitFrame.Rect.quad(margin.top, 0, margin.bottom, 0),
			}, listItems)
		end
		local separateRequiredOptional = self.props.separateRequiredOptional or false
		local verticalSpaceOffset = self.props.verticalSpaceOffset or 0
		local tokens = p.Tokens

		local options = {
			required = "CommonUI.UserAgreements.Popup.Agreement.Required",
			optional = "CommonUI.UserAgreements.Popup.Agreement.Optional",
		}

		local listItems2 = {}
		local listItems3

		if self:checkBoxPropsExist() then
			listItems3 = self:getListItemsWithCheckBoxes(
				theme,
				0,
				"REQUIRED",
				tokens,
				self.props.checkBoxStates,
				self.props.setCheckBoxStates
			)

			listItems2 = self:getListItemsWithCheckBoxes(
				theme,
				getTableCount(listItems),
				"OPTIONAL",
				tokens,
				self.props.checkBoxStates,
				self.props.setCheckBoxStates
			)
		else
			listItems3 = self:getListItems(theme)
		end

		if self.props.agreementTypeOrder then
			listItems3 = setLayoutOrderPreservingExistingOrder(listItems3, 1)
			listItems2 = setLayoutOrderPreservingExistingOrder(listItems2, getTableCount(listItems) + 4)
		else
			listItems3 = setLayoutOrder(listItems3, 1)
			listItems2 = setLayoutOrder(listItems2, getTableCount(listItems) + 4)
		end

		local disableInnerScrolling = self.props.disableInnerScrolling or false
		local text = disableInnerScrolling and "Frame" or "ScrollingFrame"

		local props = {
			LayoutOrder = layoutOrder,
			Size = if disableInnerScrolling then UDim2.new(1, 0, 0, 0) else UDim2.new(1, 0, 1, -verticalSpaceOffset),
			AutomaticSize = if disableInnerScrolling then Enum.AutomaticSize.Y else nil,
			BackgroundTransparency = 1,
			ScrollingEnabled = if disableInnerScrolling then nil else true,
			BorderSizePixel = 0,
			CanvasSize = if disableInnerScrolling then nil else UDim2.new(1, 0, 1, 0),
			ScrollingDirection = if disableInnerScrolling then nil else Enum.ScrollingDirection.Y,
			ScrollBarThickness = if disableInnerScrolling then nil else 2,
		}

		return withLocalization(options)(function(p2)
			return Roact.createElement(text, props, {
				UIListLayout = Roact.createElement("UIListLayout", {
					SortOrder = Enum.SortOrder.LayoutOrder,
				}),

				RequiredTitleText = separateRequiredOptional and Roact.createElement("Frame", {
					LayoutOrder = 0,
					Size = UDim2.new(1, 0, 0, 0),
					AutomaticSize = Enum.AutomaticSize.Y,
					BackgroundTransparency = 1,
				}, {
					Padding = Roact.createElement("UIPadding", {
						PaddingLeft = UDim.new(0, self.props.horizontalPadding or tokens.Size.Size_600),
						PaddingTop = UDim.new(0, if disableInnerScrolling then 0 else tokens.Size.Size_200),
						PaddingBottom = UDim.new(
							0,
							if self.props.listItemHeight then tokens.Size.Size_300 else tokens.Size.Size_200
						),
					}),

					TextLabel = if self.props.useLabelMediumSectionTitles
						then Roact.createElement(Text, {
							tag = "size-full-0 auto-y text-title-medium text-wrap text-align-x-left content-emphasis",
							Text = p2.required,
						})
						else Roact.createElement("TextLabel", {
							BackgroundTransparency = 1,
							Text = p2.required,
							TextSize = tokens.FontSize.FontSize_400,
							TextColor3 = tokens.Color.Content.Emphasis.Color3,
							TextTransparency = p.Theme.TextDefault.Transparency,
							FontFace = normalizeFontFace(tokens.Typography.HeadingSmall.Font),
							TextXAlignment = Enum.TextXAlignment.Left,
							AutomaticSize = Enum.AutomaticSize.Y,
							TextWrapped = true,
							Size = UDim2.new(1, 0, 0, 0),
						}),
				}),

				ItemsRequired = Roact.createFragment(listItems3),

				RequiredSectionEnd = if self.props.requiredSectionEndRef
					then Roact.createElement("Frame", {
						LayoutOrder = getTableCount(listItems) + 1,
						Size = UDim2.new(1, 0, 0, 0),
						BackgroundTransparency = 1,
						BorderSizePixel = 0,
						[Roact.Ref] = self.props.requiredSectionEndRef,
					})
					else nil,

				OptionalTitleText = separateRequiredOptional and Roact.createElement("Frame", {
					LayoutOrder = getTableCount(listItems) + 2,
					Size = UDim2.new(1, 0, 0, 0),
					AutomaticSize = Enum.AutomaticSize.Y,
					BackgroundTransparency = 1,
				}, {
					Padding = Roact.createElement("UIPadding", {
						PaddingLeft = UDim.new(0, self.props.horizontalPadding or tokens.Size.Size_600),
						PaddingTop = UDim.new(
							0,
							if self.props.listItemHeight then tokens.Size.Size_500 else tokens.Size.Size_200
						),
						PaddingBottom = UDim.new(
							0,
							if self.props.listItemHeight then tokens.Size.Size_300 else tokens.Size.Size_200
						),
					}),
					TextLabel = if self.props.useLabelMediumSectionTitles
						then Roact.createElement(Text, {
							tag = "size-full-0 auto-y text-title-medium text-wrap text-align-x-left content-emphasis",
							Text = p2.optional,
						})
						else Roact.createElement("TextLabel", {
							BackgroundTransparency = 1,
							Text = p2.optional,
							TextSize = tokens.FontSize.FontSize_400,
							TextColor3 = tokens.Color.Content.Emphasis.Color3,
							TextTransparency = p.Theme.TextDefault.Transparency,
							FontFace = normalizeFontFace(tokens.Typography.HeadingSmall.Font),
							TextXAlignment = Enum.TextXAlignment.Left,
							AutomaticSize = Enum.AutomaticSize.Y,
							TextWrapped = true,
							Size = UDim2.new(1, 0, 0, 0),
						}),
				}),

				OptionalItems = separateRequiredOptional and Roact.createFragment(listItems2),
			})
		end)
	end)
end

return UserAgreementsList