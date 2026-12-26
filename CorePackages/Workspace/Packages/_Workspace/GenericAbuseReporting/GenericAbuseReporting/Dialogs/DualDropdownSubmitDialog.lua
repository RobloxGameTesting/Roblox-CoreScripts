local GenericAbuseReporting = script:FindFirstAncestor("GenericAbuseReporting")
local parent = GenericAbuseReporting.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local UIBlox = require(parent.UIBlox)
local useLocalization = require(parent.Localization).Hooks.useLocalization
local useLocalizedStrings = require(GenericAbuseReporting.LocalizationKeys.useLocalizedStrings)
local useLayerCollector = UIBlox.Core.Layout.LayerCollector.useLayerCollector
local View = Foundation.View
local Text = Foundation.Text
local useTokens = Foundation.Hooks.useTokens
local createNextOrder = require(parent.ReactUtils).createNextOrder

local ButtonList = require(GenericAbuseReporting.Common.ButtonList)
local CommentTextField = require(GenericAbuseReporting.Common.CommentTextField)
local ReasonDropdown = require(GenericAbuseReporting.Common.ReasonDropdown)
local ScrollViewGradient = require(GenericAbuseReporting.Common.ScrollViewGradient)
local SideModal = require(GenericAbuseReporting.Common.SideModal)
local SideModalDropdownButton = require(GenericAbuseReporting.Common.SideModalDropdownButton)

local function getContentRightPadding(state: Vector2, state2: Vector2): number -- 1 equivalent call inferred from this helper
	return if state.Y > state2.Y then 16 else 1
end

local function DualDropdownSubmitDialog(props)
	local tokens = useTokens()
	local layerCollector = useLayerCollector()
	local absoluteSize = layerCollector.absoluteSize
	local isDropdownError, setIsDropdownError = React.useState(false)
	local isDropdownError2, setIsDropdownError2 = React.useState(false)
	local state, setState = React.useState("")
	local state2, setState2 = React.useState("")
	local state3, setState3 = React.useState("")
	local state4, setState4 = React.useState("")
	local state5, setState5 = React.useState("")
	local state6, setState6 = React.useState(false)
	local state7, setState7 = React.useState(false)
	local closeWithAnimation, setCloseWithAnimation = React.useState(false)
	local text, setText = React.useState("")

	local ref = React.useRef(nil)
	local state8, setState8 = React.useState(Vector2.zero)
	local state9, setState9 = React.useState(Vector2.zero)

	local localizedStrings = useLocalizedStrings()
	local localization = useLocalization({
		submitDialogProblemSubheading = "Feature.ReportAbuse.Label.WhatWasWrong",
		submitDialogSurfaceSubheading = "Feature.ReportAbuse.Label.WhereDidItHappen",
		selectOnePrompt = "Feature.ReportAbuse.Label.PleaseSelectOne",
		submitDialogCommentSubheading = "Feature.ReportAbuse.Label.TellUsWhatHappenedNoOptional",
		submitDialogTextBoxPlaceholder = "Feature.SettingsHub.Label.ReportComment",
		submitDialogOptional = "Feature.ReportAbuse.Label.Optional",
		chooseOne = "Feature.ReportAbuse.Label.ChooseOne",
	})

	local nextOrder = createNextOrder()

	React.useLayoutEffect(function()
		if ref.current then
			local scrollingFrame = ref.current:FindFirstChildWhichIsA("ScrollingFrame")
			if scrollingFrame then
				setState8(scrollingFrame.AbsoluteCanvasSize)
				setState9(scrollingFrame.AbsoluteWindowSize)

				local absoluteCanvasSizeChangedConnection = scrollingFrame:GetPropertyChangedSignal("AbsoluteCanvasSize")
					:Connect(function()
						setState8(scrollingFrame.AbsoluteCanvasSize)
					end)

				local absoluteWindowSizeChangedConnection = scrollingFrame:GetPropertyChangedSignal("AbsoluteWindowSize")
					:Connect(function()
						setState9(scrollingFrame.AbsoluteWindowSize)
					end)
				return function()
					absoluteCanvasSizeChangedConnection:Disconnect()
					absoluteWindowSizeChangedConnection:Disconnect()
				end
			end
		else
			setState8(Vector2.zero)
			setState9(Vector2.zero)
		end
		return function() end
	end, { ref.current, absoluteSize })

	local onActivated = React.useCallback(function()
		props.onSubmit(state, state4, text)
	end, { props.onSubmit, state, state4, text })

	local validateState = React.useCallback(function(): boolean
		if state ~= "" and state4 ~= "" then
			return true
		end
		if state == "" then
			setIsDropdownError(true)
		end
		if state4 == "" then
			setIsDropdownError2(true)
		end
		return false
	end, { state, state4, setIsDropdownError, setIsDropdownError2 })

	local onAbandon = React.useCallback(function()
		setState6(false)
		setState7(false)
	end, { setState6, setState7 })

	return React.createElement(
		View,
		{ tag = "size-full auto-xy" },
		{
			ReportFlowModal = React.createElement(SideModal, {
				screenSize = absoluteSize,
				buttonProps = {
					text = localizedStrings.formSubmit,
					onActivated = onActivated,
					validateState = validateState,
				},
				footerContent = props.footerContent,
				onAbandon = props.onAbandon,
				title = localizedStrings.formTitle,
				width = math.min(400, absoluteSize.X - 50),
				height = math.min(500, absoluteSize.Y - 50),
			}, {
				SubmitReportFrame = React.createElement(ScrollViewGradient, {
					Size = UDim2.new(1, 0, 1, 0),
					ref = ref,
					gradientHeight = 40,
				}, {
					Layout = React.createElement("UIListLayout", {
						Padding = UDim.new(0, 30),
						FillDirection = Enum.FillDirection.Vertical,
						HorizontalAlignment = Enum.HorizontalAlignment.Left,
						SortOrder = Enum.SortOrder.LayoutOrder,
					}),
					Padding = React.createElement("UIPadding", {
						PaddingBottom = UDim.new(0, 10),

						PaddingLeft = UDim.new(0, 1),

						PaddingRight = UDim.new(0, getContentRightPadding(state8, state9)), -- inferred equivalent call
					}),
					ReportProblemFrame = React.createElement(View, {
						ZIndex = 3,
						tag = "size-full-0 auto-y col align-x-left",
						LayoutOrder = nextOrder(),
					}, {
						ProblemHeading = React.createElement(Text, {
							Text = "1. " .. localization.submitDialogProblemSubheading,
							fontStyle = tokens.Typography.TitleLarge,
							textStyle = tokens.Color.Content.Emphasis,
							tag = "auto-xy padding-bottom-medium",
							LayoutOrder = nextOrder(),
						}),
						ProblemDropdownPosition = React.createElement(View, {
							Size = UDim2.new(1, 0, 0, 48),
							tag = "col align-x-left",
							LayoutOrder = nextOrder(),
						}, {
							ProblemDropdown = React.createElement(SideModalDropdownButton, {
								setDropdownError = setIsDropdownError,
								onActivated = function()
									setState6(true)
									setCloseWithAnimation(false)
								end,
								title = localization.submitDialogProblemSubheading,
								text = state2 ~= "" and state2 or localization.chooseOne,
								isDropdownError = isDropdownError,
							}),
							ProblemSubtext = React.createElement(Text, {
								Text = isDropdownError and localization.selectOnePrompt or state3,
								TextWrapped = true,

								TextXAlignment = Enum.TextXAlignment.Left,
								fontStyle = tokens.Typography.BodySmall,
								textStyle = isDropdownError and tokens.Color.System.Alert or tokens.Color.Content.Muted,
								tag = "auto-xy padding-top-xxsmall",
								LayoutOrder = nextOrder(),
							}),
						}),
					}),
					ReportSurfaceFrame = React.createElement(View, {
						tag = "size-full-0 auto-y col align-x-left",
						LayoutOrder = nextOrder(),
					}, {
						SurfaceHeading = React.createElement(Text, {
							Text = "2. " .. localization.submitDialogSurfaceSubheading,
							fontStyle = tokens.Typography.TitleLarge,
							textStyle = tokens.Color.Content.Emphasis,
							tag = "auto-xy padding-bottom-medium",
							LayoutOrder = nextOrder(),
						}),
						SurfaceDropdownPosition = React.createElement(View, {
							Size = UDim2.new(1, 0, 0, 48),
							tag = "col align-x-left",
							LayoutOrder = nextOrder(),
						}, {
							SurfaceDropdown = React.createElement(SideModalDropdownButton, {
								setDropdownError = setIsDropdownError2,
								onActivated = function()
									setState7(true)
									setCloseWithAnimation(false)
								end,
								title = localization.submitDialogSurfaceSubheading,
								text = state4 ~= "" and state5 or localization.chooseOne,
								isDropdownError = isDropdownError2,
							}),
							SurfaceSubtext = React.createElement(Text, {
								Text = isDropdownError2 and localization.selectOnePrompt or "",
								TextWrapped = true,
								TextXAlignment = Enum.TextXAlignment.Left,
								fontStyle = tokens.Typography.BodySmall,
								textStyle = tokens.Color.System.Alert,
								tag = "auto-xy padding-top-xxsmall",
								LayoutOrder = nextOrder(),
							}),
						}),
					}),
					ReportCommentFrame = React.createElement(View, {
						tag = "size-full-0 auto-y col align-x-left",
						LayoutOrder = nextOrder(),
					}, {
						CommentHeading = React.createElement(Text, {
							Text = "3. " .. localization.submitDialogCommentSubheading,
							fontStyle = tokens.Typography.TitleLarge,
							textStyle = tokens.Color.Content.Emphasis,
							tag = "auto-xy padding-bottom-medium",
							LayoutOrder = nextOrder(),
						}),
						CommentTextContainer = React.createElement(View, {
							tag = "size-full-0 auto-y col align-x-left stroke-thick stroke-default radius-medium",
							LayoutOrder = nextOrder(),
						}, {
							CommentTextField = React.createElement(CommentTextField, {
								text = text,
								backgroundColor3 = tokens.Color.Surface.Surface_100.Color3,
								placeholderText = localization.submitDialogTextBoxPlaceholder,
								onUpdate = setText,
								layoutOrder = nextOrder(),
							}),
						}),
						CommentSubtext = React.createElement(Text, {
							Text = localization.submitDialogOptional,
							TextWrapped = true,
							TextXAlignment = Enum.TextXAlignment.Left,
							fontStyle = tokens.Typography.CaptionSmall,
							tag = "auto-xy padding-top-xxsmall",
							LayoutOrder = nextOrder(),
						}),
					}),
				}),
			}),
			DropdownSideModalBackground = if state6 or state7
				then React.createElement(
					View,
					{ tag = "size-full" },
					{
						DropdownSideModalContainer = React.createElement(
							View,
							{ tag = "size-full" },
							{
								DropdownSideModal = React.createElement(SideModal, {
									screenSize = absoluteSize,
									title = if state6
										then localization.submitDialogProblemSubheading
										else localization.submitDialogSurfaceSubheading,
									width = math.min(400, absoluteSize.X - 50) - 50,
									height = math.min(500, absoluteSize.Y - 50) - 50,
									onAbandon = onAbandon,
									closeWithAnimation = closeWithAnimation,
								}, {
									ScrollView = React.createElement(ScrollViewGradient, {
										Size = UDim2.new(1, 0, 1, 0),
										gradientHeight = 48,
									}, {
										Padding = React.createElement("UIPadding", {
											PaddingRight = UDim.new(0, 16),
										}),
										ButtonList = React.createElement(ButtonList, {
											options = if state6 then props.reportProblems else props.reportSurfaces,
											onSelected = function(p: string, p2: string)
												if state6 then
													setState(p)
													setState2(p2)
													setIsDropdownError(false)
												else
													setState4(p)
													setState5(p2)
													setIsDropdownError2(false)
												end
												setCloseWithAnimation(true)
											end,
											setDescription = if state6 then setState3 else nil,
											defaultValue = if state6 then state else state4,
										}),
									}),
								}),
							}
						),
					}
				)
				else nil,
		}
	)
end

return DualDropdownSubmitDialog