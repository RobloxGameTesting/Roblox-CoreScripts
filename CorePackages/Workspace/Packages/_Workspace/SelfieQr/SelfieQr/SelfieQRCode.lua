local AvatarCreationService = game:GetService("AvatarCreationService")

local SelfieQr = script:FindFirstAncestor("SelfieQr")
local parent = SelfieQr.Parent

local FocusNavigationUtils = require(parent.FocusNavigationUtils)
local Foundation = require(parent.Foundation)
local Http = require(parent.Http)
local Localization = require(parent.Localization)
local Promise = require(parent.Promise)
local QRCodeDisplay = require(parent.QRCodeDisplay)
local React = require(parent.React)
local ReactFocusNavigation = require(parent.ReactFocusNavigation)
local Responsive = require(parent.Responsive)
local RoactNetworking = require(parent.RoactServiceTags).RoactNetworking
local useRoactService = require(parent.RobloxAppHooks).useRoactService

local Dialog = Foundation.Dialog
local DialogSize = Foundation.Enums.DialogSize
local DisplayQRCode = QRCodeDisplay.DisplayQRCode
local FocusNavigationEventNameEnum = FocusNavigationUtils.FocusNavigationEventNameEnum
local Image = Foundation.Image
local Icon = Foundation.Icon
local Url = Http.Url
local useLocalization = Localization.Hooks.useLocalization
local useTokens = Foundation.Hooks.useTokens

local defineFastFlag = game:DefineFastFlag("AdoptStyleTokens", false)
local defineFastFlag2 = game:DefineFastFlag("AllowQrEnlargeUniversally", false)
local defineFastFlag3 = game:DefineFastFlag("ConsoleCloseAffordanceFix", false)
local defineFastFlag4 = game:DefineFastFlag("EnableTimeoutUI", false)
local duration = game:DefineFastInt("SelfieQrTimeoutSeconds", 120)

local xStaticApiKey = game:DefineFastString("DebugAvatarGenerationStaticApiKey", "NOT_SET")

local v = { [Enum.KeyCode.ButtonB] = FocusNavigationEventNameEnum.NavigateBack }

local function SelfieQRCodeView(props)
	local tokens = useTokens()

	return React.createElement("Frame", {
		Size = props.outerSize,
		Position = UDim2.fromScale(0.5, 0.5),
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = if defineFastFlag4 and props.errorOccurred
			then tokens.Color.Extended.Gray.Gray_1000.Color3
			elseif defineFastFlag then tokens.Color.Extended.White.White_0.Color3
			else Color3.fromRGB(255, 255, 255),
		ClipsDescendants = true,
	}, {
		QRContainer = if not defineFastFlag4 or not props.errorOccurred
			then React.createElement("Frame", {
				Size = UDim2.fromOffset(props.sideLength, props.sideLength),
				Position = UDim2.fromScale(0.5, 0.5),
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundTransparency = if defineFastFlag then tokens.Color.None.Transparency else 1,
			}, {
				DisplayQRCode = React.createElement(DisplayQRCode, {
					toEncode = props.url,
					ecLevel = QRCodeDisplay.ECLevels.EC_LEVEL_4,
					sideLength = props.sideLength,
				}),
			})
			else nil,

		LogoContainer = if not defineFastFlag4 or not props.errorOccurred
			then React.createElement("Frame", {
				Size = UDim2.new(0.3, 0, 0.3, 0),
				Position = UDim2.new(0.5, 0, 0.5, 0),
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundColor3 =
					if defineFastFlag then tokens.Color.Extended.Black.Black_0.Color3 else Color3.fromRGB(0, 0, 0),
				ZIndex = 10,
				ClipsDescendants = true,
			}, {
				Corner = React.createElement("UICorner", { CornerRadius = UDim.new(0.125, 0) }),
				Stroke = React.createElement("UIStroke", {
					Color = tokens.Color.Extended.White.White_0.Color3,
					Thickness = 1,
					ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
					LineJoinMode = Enum.LineJoinMode.Round,
				}),

				Icon = React.createElement(Image, {
					Size = if defineFastFlag then UDim2.fromScale(1, 1) else UDim2.new(0.75, 0, 0.75, 0),
					AnchorPoint = Vector2.new(0.5, 0.5),
					Position = UDim2.fromScale(0.5, 0.5),
					BackgroundTransparency = if defineFastFlag then nil else 1,
					Image = defineFastFlag and "rbxasset://textures/ui/LuaApp/ExternalSite/roblox@3x.png"
						or "icons/logo/block",
					ZIndex = 11,
				}),
			})
			else nil,

		Corner = React.createElement("UICorner", { CornerRadius = UDim.new(0.065, 0) }),
		Constraint = React.createElement("UIAspectRatioConstraint", {
			AspectRatio = 1,
			AspectType = Enum.AspectType.FitWithinMaxSize,
			DominantAxis = Enum.DominantAxis.Width,
		}),
	})
end

local function getJobStatus(roactService, text)
	return roactService(text, "GET", { headers = { ["X-Static-Api-Key"] = xStaticApiKey } }):andThen(
		function(p)
			local responseBody = p.responseBody
			if not responseBody then
				return Promise.reject("Invalid response from getJobStatus")
			end

			return responseBody
		end
	)
end

local function SelfieQRCode(props)
	local state, setState = React.useState(false)
	local isDirectional = Responsive.usePreferredInput() == Responsive.Input.Directional
	local state2, setState2 = React.useState(false)
	local state3, setState3 = React.useState(false)
	local roactService = useRoactService(RoactNetworking)
	local tokens = useTokens()

	local localization = useLocalization({
		title = {
			"AvatarGeneration.SelfieConsent.QRTitle",
			fontStart = '<font weight="heavy" size="24">',
			fontEnd = "</font>",
		},

		body = {
			"AvatarGeneration.SelfieConsent.QRBody",
			fontStart = '<font size="18">',
			fontEnd = "</font>",
		},
		errorTitle = {
			"AvatarGeneration.SelfieConsent.QRErrorTitle",
			fontStart = '<font weight="heavy" size="24">',
			fontEnd = "</font>",
		},
		errorBody = {
			"AvatarGeneration.SelfieConsent.QRErrorBody",
			fontStart = '<font size="18">',
			fontEnd = "</font>",
		},
	})

	local function handleError() -- 3 equivalent calls inferred from this helper
		setState3(true)
		setState(false)
		setState2(false)
	end

	React.useEffect(function()
		local thread
		local thread2 = task.delay(duration, function()
			if defineFastFlag4 then
				handleError() -- inferred equivalent call
			else
				props.displaySelfieQRCode(false)
				AvatarCreationService:HandleSelfieQRResult(false, "job not completed within time limit")
			end
		end)

		local function poll(text)
			getJobStatus(roactService, text)
				:andThen(function(p)
					if p.status == "done" then
						local fileId = p.fileIds and p.fileIds[1]
						props.displaySelfieQRCode(false)
						AvatarCreationService:HandleSelfieQRResult(true, fileId)
					elseif p.status == "cancelled" or p.status == "error" then
						if defineFastFlag4 then
							handleError() -- inferred equivalent call
						else
							props.displaySelfieQRCode(false)
							AvatarCreationService:HandleSelfieQRResult(false, "job polling failed")
						end
					else
						thread = task.delay(1, function()
							poll(text)
						end)
					end
				end)
				:catch(function(_)
					if defineFastFlag4 then
						handleError() -- inferred equivalent call
					else
						props.displaySelfieQRCode(false)
						AvatarCreationService:HandleSelfieQRResult(false, "job polling failed")
					end
				end)
		end

		local text = string.format("%sml-runtime-gateway/v0.2/jobs/%s", Url.APIS_URL, props.jobId)
		poll(text)

		return function()
			if thread then
				task.cancel(thread)
			end
			if thread2 then
				task.cancel(thread2)
			end
		end
	end, {})

	local props2 = {
		size = DialogSize.Medium,
		ZIndex = 2,
	}

	if not isDirectional then
		function props2:onClose()
			props.displaySelfieQRCode(false)
			if defineFastFlag4 then
				AvatarCreationService:HandleSelfieQRResult(
					false,
					"QR code closed before job completed or session expired"
				)
			else
				AvatarCreationService:HandleSelfieQRResult(false, "QR code closed before job completed")
			end
		end
	end

	local eventMap = if defineFastFlag3 then ReactFocusNavigation.useEventMap(v) else nil
	local callback = React.useCallback(function(object)
		local eventData = object.eventData
		if eventData and eventData.UserInputState == Enum.UserInputState.End then
			object:cancel()

			if state then
				setState(false)
			else
				props.displaySelfieQRCode(false)
				if defineFastFlag4 then
					AvatarCreationService:HandleSelfieQRResult(
						false,
						"QR code closed before job completed or session expired"
					)
				else
					AvatarCreationService:HandleSelfieQRResult(false, "QR code closed before job completed")
				end
			end
		end
	end, { state, props.displaySelfieQRCode })

	local eventHandler
	if defineFastFlag3 then
		eventHandler = ReactFocusNavigation.useEventHandler(
			FocusNavigationEventNameEnum.NavigateBack,
			callback,
			nil,
			eventMap
		)
	end

	if state then
		return React.createElement(
			"Frame",
			{
				ref = if defineFastFlag3 then eventHandler else nil,
				Size = UDim2.new(1, 0, 1, 0),
				BackgroundColor3 =
					if defineFastFlag then tokens.Color.Extended.Black.Black_60.Color3 else Color3.fromRGB(0, 0, 0),
				BackgroundTransparency =
					if defineFastFlag then tokens.Color.Extended.Black.Black_60.Transparency else 0.4,
				ZIndex = 7,
			},
			{
				InvisibleCloseButton = React.createElement("TextButton", {
					Size = UDim2.new(1, 0, 1, 0),
					BackgroundTransparency =
						if defineFastFlag then tokens.Color.ActionUtility.Background.Transparency else 1,

					Text = "",
					ZIndex = if not defineFastFlag3 then 5 else nil,
					[React.Event.Activated] = if not ((not defineFastFlag2 or isDirectional) and defineFastFlag3)
						then function()
							setState(false)
						end
						else nil,
				}),

				QRCodeArea = React.createElement(SelfieQRCodeView, {
					url = props.url,
					sideLength = 500,
					outerSize = UDim2.fromOffset(600, 600),
					errorOccurred = if defineFastFlag4 then state3 else nil,
				}),
			}
		)
	end

	return React.createElement("Frame", {
		ref = if defineFastFlag3 then eventHandler else nil,
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundColor3 =
			if defineFastFlag then tokens.Color.Extended.Black.Black_0.Color3 else Color3.fromRGB(0, 0, 0),
		BackgroundTransparency = if defineFastFlag then tokens.Color.None.Transparency else 1,
		ZIndex = 0,
	}, {
		InvisibleCloseButton = if not defineFastFlag3
			then React.createElement("TextButton", {
				Size = UDim2.new(1, 0, 1, 0),
				BackgroundTransparency =
					if defineFastFlag then tokens.Color.ActionUtility.Background.Transparency else 1,

				Text = "",
				ZIndex = 1,
				[React.Event.Activated] = function()
					props.displaySelfieQRCode(false)
					AvatarCreationService:HandleSelfieQRResult(false, "QR code closed before job completed")
				end,
			})
			else nil,

		Dialog = React.createElement(Dialog.Root, props2, {
			DialogContent = React.createElement(Dialog.Content, nil, {
				Layout = React.createElement("UIListLayout", {
					HorizontalAlignment = Enum.HorizontalAlignment.Center,
					SortOrder = Enum.SortOrder.LayoutOrder,
					Padding = if defineFastFlag then UDim.new(0, tokens.Padding.Small) else UDim.new(0, 10),
				}),

				TopSpacer = React.createElement("Frame", {
					Size = if defineFastFlag then UDim2.fromOffset(0, 56) else UDim2.new(0, 0, 0, 50),
					BackgroundTransparency = if defineFastFlag then tokens.Color.None.Transparency else 1,
					LayoutOrder = 0,
				}),

				HoverFrame = React.createElement("Frame", {
					Size = UDim2.new(1, 0, 0, 0),
					AutomaticSize = Enum.AutomaticSize.Y,
					BackgroundTransparency = 1,
					LayoutOrder = 1,
				}, {
					Layout = React.createElement("UIListLayout", {
						HorizontalAlignment = Enum.HorizontalAlignment.Center,
						VerticalAlignment = Enum.VerticalAlignment.Center,
					}),

					InteractiveArea = React.createElement("TextButton", {
						Text = "",
						Size = UDim2.new(0.65, 0, 0, 0),
						BackgroundTransparency =
							if defineFastFlag then tokens.Color.ActionUtility.Background.Transparency else 1,

						AutoButtonColor = false,
						[React.Event.MouseEnter] = function()
							if defineFastFlag4 and state3 then
								return
							end
							if defineFastFlag2 or isDirectional then
								setState2(true)
							end
						end,
						[React.Event.MouseLeave] = function()
							setState2(false)
						end,
						[React.Event.Activated] = function()
							if defineFastFlag4 and state3 then
								return
							end
							if defineFastFlag2 or isDirectional then
								setState(true)
								if defineFastFlag4 then
									setState2(false)
								end
							end
						end,
					}, {
						Constraint = React.createElement("UIAspectRatioConstraint", {
							AspectRatio = 1,
							AspectType = Enum.AspectType.ScaleWithParentSize,
							DominantAxis = Enum.DominantAxis.Width,
						}),

						BorderFrame = React.createElement("Frame", {
							Size = UDim2.new(0.98, 0, 0.98, 0),
							Position = UDim2.fromScale(0.5, 0.5),
							AnchorPoint = Vector2.new(0.5, 0.5),
							BackgroundTransparency = tokens.Color.ActionEmphasis.Border.Transparency,
						}, {
							Stroke = React.createElement("UIStroke", {
								Color = if defineFastFlag
									then tokens.Color.Extended.White.White_0.Color3
									else Color3.fromRGB(255, 255, 255),
								Thickness = 3,
								ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
								LineJoinMode = Enum.LineJoinMode.Round,
								Transparency = if defineFastFlag
									then state2 and tokens.Color.ActionEmphasis.Foreground.Transparency or tokens.Color.ActionEmphasis.Border.Transparency
									elseif state2 then 0
									else 1,
							}),

							Corner = React.createElement("UICorner", {
								CornerRadius = UDim.new(0.075, 0),
							}),
						}),
						QRCodeArea = React.createElement(SelfieQRCodeView, {
							url = props.url,
							sideLength = 225,
							outerSize = UDim2.new(0.95, 0, 0.95, 0),
							errorOccurred = if defineFastFlag4 then state3 else nil,
						}),
					}),
				}),

				BottomSpacer = React.createElement("Frame", {
					Size = if defineFastFlag then UDim2.fromOffset(0, tokens.Gap.XXLarge) else UDim2.new(0, 0, 0, 30),
					BackgroundTransparency = if defineFastFlag then tokens.Color.None.Transparency else 1,
					LayoutOrder = 2,
				}),
				TextContainerWrapper = React.createElement("Frame", {
					Size = UDim2.new(1, 0, 0, tokens.Size.Size_2000),
					BackgroundTransparency = tokens.Color.None.Transparency,
					LayoutOrder = 3,
				}, {
					Layout = if not defineFastFlag4
						then React.createElement("UIListLayout", {
							SortOrder = Enum.SortOrder.LayoutOrder,
							HorizontalAlignment = Enum.HorizontalAlignment.Center,
						})
						else nil,

					TextAndIconContainer = if defineFastFlag4
						then React.createElement("Frame", {
							Size = UDim2.new(1, 0, 1, 0),
							BackgroundTransparency = tokens.Color.None.Transparency,
						}, {
							Layout = React.createElement("UIListLayout", {
								FillDirection =
									if state3 then Enum.FillDirection.Horizontal else Enum.FillDirection.Vertical,
								SortOrder = Enum.SortOrder.LayoutOrder,
								HorizontalAlignment = Enum.HorizontalAlignment.Left,
								VerticalAlignment = Enum.VerticalAlignment.Top,
								Padding = UDim.new(0, tokens.Gap.Medium),
							}),
							WarningIcon = if state3
								then React.createElement(Icon, {
									name = Foundation.Enums.IconName.TriangleExclamation,
									size = tokens.Size.Size_700,
									BackgroundTransparency = tokens.Color.None.Transparency,
									LayoutOrder = 1,
								})
								else nil,

							TextContent = React.createElement("Frame", {
								Size = if state3 then UDim2.new(1, -48, 0, 0) else UDim2.fromScale(1, 0),
								AutomaticSize = Enum.AutomaticSize.Y,
								BackgroundTransparency = tokens.Color.None.Transparency,
								LayoutOrder = 2,
							}, {
								Layout = React.createElement("UIListLayout", {
									SortOrder = Enum.SortOrder.LayoutOrder,
									HorizontalAlignment = Enum.HorizontalAlignment.Left,
									Padding = UDim.new(0, tokens.Gap.Small),
								}),
								TitleText = React.createElement(Dialog.Text, {
									Text = if state3 then localization.errorTitle else localization.title,
									LayoutOrder = 3,
									TextXAlignment =
										if state3 then Enum.TextXAlignment.Left else Enum.TextXAlignment.Center,
									Font = Enum.Font.SourceSansBold,
								}),
								DialogText = React.createElement(Dialog.Text, {
									Text = if state3 then localization.errorBody else "",
									LayoutOrder = 4,
									TextXAlignment = Enum.TextXAlignment.Left,
								}),
							}),
						})
						else nil,

					TitleText = if not defineFastFlag4
						then React.createElement(Dialog.Text, {
							Text = localization.title,
							LayoutOrder = 3,
							Font = Enum.Font.SourceSansBold,
						})
						else nil,

					DialogText = if not defineFastFlag4
						then React.createElement(Dialog.Text, {
							Text = localization.body,
							LayoutOrder = 4,
						})
						else nil,
				}),
			}),
		}),
	})
end

return SelfieQRCode