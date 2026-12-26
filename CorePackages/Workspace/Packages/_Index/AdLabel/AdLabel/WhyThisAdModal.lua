local WebViewService = game:GetService("WebViewService")
local BrowserService = game:GetService("BrowserService")
local HttpService = game:GetService("HttpService")

local parent = script.Parent
local parent2 = parent.Parent
local React = require(parent2.React)
local Foundation = require(parent2.Foundation)
local Localization = require(parent2.Localization)
local Dialog = Foundation.Dialog
local View = Foundation.View
local Text = Foundation.Text
local useTokens = Foundation.Hooks.useTokens
local AdDisclosureTelemetry = require(parent.AdDisclosureTelemetry)

local FStringLuaAppAdPreferencesUrl = require(parent2.SharedFlags).FStringLuaAppAdPreferencesUrl
local GetFFlagEnableUnifiedWebViews = require(parent2.SharedFlags).GetFFlagEnableUnifiedWebViews

local useLocalization = Localization.Hooks.useLocalization

local function WhyThisAdModal(props)
	local localization = useLocalization({
		whyThisAd = "Feature.GameDetails.Label.WhyThisAd",
		adPreferences = "Feature.GameDetails.Message.AdPreferences",
	})
	local tokens = useTokens()

	return React.createElement(Dialog.Root, {
		onClose = props.onClose,
		hasBackdrop = true,
		disablePortal = false,
	}, {
		DialogTitle = React.createElement(Dialog.Title, { text = localization.whyThisAd }),

		DialogContent = React.createElement(Dialog.Content, {}, {
			ContentView = React.createElement(
				View,
				{ tag = "col auto-xy gap-small" },
				{
					DialogText = React.createElement(Dialog.Text, {
						Text = props.adDisclosureBody,
						LayoutOrder = 1,
					}),

					AdPreferences = if props.showAdPreferencesUrl
						then React.createElement(Text, {
							Text = localization.adPreferences,
							textStyle = tokens.Color.Content.Link,
							fontStyle = tokens.Typography.BodyMedium,
							tag = "auto-xy",
							onActivated = function()
								AdDisclosureTelemetry.logAdPreferencesLinkClicked()

								if GetFFlagEnableUnifiedWebViews() then
									local onWindowClosedConnection
									onWindowClosedConnection = WebViewService.OnWindowClosed:Connect(function()
										WebViewService:CloseWindow()
										if onWindowClosedConnection then
											onWindowClosedConnection:Disconnect()
											onWindowClosedConnection = nil
										end
									end)

									WebViewService:OpenWindow(
										FStringLuaAppAdPreferencesUrl,
										localization.adPreferences,
										true
									)
									return
								end

								local json = HttpService:JSONEncode({
									command = "open",
									url = FStringLuaAppAdPreferencesUrl,
									title = localization.adPreferences,
									visible = true,
									isGenericWebview = true,
								})
								BrowserService:SendCommand(json)
							end,
							LayoutOrder = 2,
						})
						else nil,
				}
			),
		}),
	})
end

return React.memo(WhyThisAdModal)