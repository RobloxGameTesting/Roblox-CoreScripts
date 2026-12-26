local ContactImporter = script:FindFirstAncestor("ContactImporter")
local parent = ContactImporter.Parent
local dependencies = require(ContactImporter.dependencies)

local useAppPolicy = require(parent.UniversalAppPolicy).useAppPolicy
local RoactUtils = require(parent.RoactUtils)
local useDispatch = RoactUtils.Hooks.RoactRodux.useDispatch

local Roact = dependencies.Roact
local React = dependencies.React
local UIBlox = dependencies.UIBlox
local useLocalization = dependencies.useLocalization
local useStyle = dependencies.useStyle

local FullPageModal = UIBlox.App.Dialog.Modal.FullPageModal
local ButtonType = UIBlox.App.Button.Enum.ButtonType

local StyledTextLabel = UIBlox.App.Text.StyledTextLabel
local HorizontalPageMargin = UIBlox.App.Container.HorizontalPageMargin
local SectionList = dependencies.SectionList

local TextKeys = require(ContactImporter.Common.TextKeys)
local ContactsListEntry = require(ContactImporter.ContactsList.Components.ContactsListEntry)
local ContactsListInviteEntry = require(ContactImporter.ContactsList.Components.ContactsListInviteEntry)
local ContactsEmptyList = require(ContactImporter.ContactsList.Components.ContactsEmptyList)
local ContactsUploadErrorModal = require(ContactImporter.ContactsList.Components.ContactsUploadErrorModal)
local ContactsGlimmer = require(ContactImporter.ContactsList.Components.ContactsGlimmer)

local ContactsSyncWarningMessage = require(ContactImporter.ContactsList.Components.ContactsSyncWarningMessage)

local EventNames = require(ContactImporter.Analytics).EventNames
local LocalTypes = require(ContactImporter.Common.LocalTypes)

local ContactsListSearchBar = require(ContactImporter.ContactsList.Components.ContactsListSearchBar)
local Dash = dependencies.Dash

local Foundation = require(parent.Foundation)
local InputLabel = Foundation.InputLabel
local InputLabelSize = Foundation.Enums.InputLabelSize

local AppPage = require(parent.RobloxAppEnums).AppPage
local NavigationRodux = require(parent.NavigationRodux)
local NavigateDown = NavigationRodux.Thunks.NavigateDown
local FFlagSignalsNavP3Dispatch = require(parent.SharedFlags).FFlagSignalsNavP3Dispatch

local navigationCommands =
	if FFlagSignalsNavP3Dispatch then require(parent.RobloxAppNavigation).NavigationCommands else nil

local ContactImportButtonsIXP = require(ContactImporter.Flags.ContactImportButtonsIXP)

local defineFastFlag = game:DefineFastFlag("ContactImportButtonsExperimentEnabled", false)

local IXPService = game:GetService("IXPService")
local uprankContactsWithEmoji = require(ContactImporter.Utils).uprankContactsWithEmoji
local FFlagContactsListEmojiSorting = require(ContactImporter.Flags.FFlagContactsListEmojiSorting)
local defineFastFlag2 = game:DefineFastFlag("ContactsListEmojiSortingIxpEnabled", false)

local defineFastString = game:DefineFastString("ContactsListEmojiSortingIxpLayer", "Social.ContactListEmojiSorting")
local FFlagQRCodeCopyUpdates = require(parent.SharedFlags).FFlagQRCodeCopyUpdates
local FStringCanAccessTrustedContactsAmpFeature = require(parent.SharedFlags).FStringCanAccessTrustedContactsAmpFeature
local FStringIsUserInTcEligibleCountryAmpFeature = require(parent.SharedFlags).FStringIsUserInTcEligibleCountryAmpFeature
local FFlagTCPolicyCheckRedirect = require(parent.SharedFlags).FFlagTCPolicyCheckRedirect
local FStringCanAccessTrustedContactsAmpNameSpace = require(parent.SharedFlags).FStringCanAccessTrustedContactsAmpNameSpace
local AmpApiProvider = require(parent.AmpUpsell).AmpApiProvider
local AmpEnums = require(parent.AmpUpsell).AmpEnums

local UserInputService = dependencies.UserInputService

local function ContactsList(props)
	local appPolicy = useAppPolicy(function(p)
		return p.getWebViewSupport()
	end)

	local style = useStyle()
	local dispatch = useDispatch()

	local localization = useLocalization({
		fromContactsText = TextKeys.ON_ROBLOX,
		inviteToRobloxText = TextKeys.INVITE_TO_ROBLOX,
		contactsListBlurb = TextKeys.CONTACTS_LIST_DESCRIPTION,
		contactsListTFEducationBlurb = TextKeys.ADD_CONTACTS_AS_TRUSTED_FRIENDS_DESCRIPTION,
		connectWithFriends = TextKeys.CONTACTS_LIST_TITLE,
		closeModal = TextKeys.CLOSE_MODAL,
		goToAddFriends = TextKeys.GO_TO_ADD_FRIENDS,
		searchContacts = TextKeys.SEARCH_CONTACTS,
		learnMore = "Feature.Chat.Action.LearnMore",
	})

	local isRemoveCloseButtonExperimentEnabled = if defineFastFlag
		then ContactImportButtonsIXP.useIsRemoveCloseButtonExperimentEnabled({ isExposureEnabled = true })
		else false
	local function fn(p, list, data)
		local v = if #list ~= 0 then { { isSectionDivider = true } } else nil
		Dash.append(p, list, v, data)
	end

	local function onActivated()
		props.closeModal(EventNames.CloseContactListButton)
	end

	local function onCloseClicked()
		props.closeModal(EventNames.CloseContactListCross)
	end

	local onActivated2 = React.useCallback(function()
		local v = {
			name = AppPage.GenericWebPage,
			detail = "https://en.help.roblox.com/hc/en-us/articles/37725513985812",
			extraProps = { title = "" },
		}

		if FFlagSignalsNavP3Dispatch then
			navigationCommands.down(navigationCommands.fromLegacyPage(v))
		else
			dispatch(NavigateDown(v, nil))
		end
	end, { dispatch })

	local state, setState = React.useState("")

	local function fn2(p) -- 4 equivalent calls inferred from this helper
		return Dash.filter(p, function(options): boolean
			if options.contactName ~= nil then
				if not options.contactName:match("^%s*$") then
					return string.find(string.lower(options.contactName or ""), string.lower(state)) ~= nil
				end
				return false
			end
			return string.find(string.lower(options.contactName or ""), string.lower(state)) ~= nil
		end)
	end

	local v = if FFlagContactsListEmojiSorting
		then React.useMemo(function()
			return uprankContactsWithEmoji(props.matchedContacts)
		end, { props.matchedContacts })
		else nil

	local v2 = if FFlagContactsListEmojiSorting
		then React.useMemo(function()
			return uprankContactsWithEmoji(props.deviceContacts)
		end, { props.deviceContacts })
		else nil

	local data = if FFlagContactsListEmojiSorting then fn2(v) else fn2(props.matchedContacts) -- inferred equivalent call

	local data2 = if FFlagContactsListEmojiSorting then fn2(v2) else fn2(props.deviceContacts) -- inferred equivalent call

	if defineFastFlag2 then
		React.useEffect(function()
			IXPService:LogFlagLinkedUserLayerExposure(defineFastString)
		end, {})
	end

	local state2, setState2 = React.useState(false)

	if FFlagQRCodeCopyUpdates then
		React.useEffect(function()
			local ampFeature
			if FFlagTCPolicyCheckRedirect then
				ampFeature = FStringIsUserInTcEligibleCountryAmpFeature
			else
				ampFeature = FStringCanAccessTrustedContactsAmpFeature
			end

			local upsellFeatureAccess = AmpApiProvider.upsellFeatureAccess(
				ampFeature,
				{},
				FStringCanAccessTrustedContactsAmpNameSpace
			)
			if upsellFeatureAccess.access == AmpEnums.AccessResponseEnum.Granted then
				setState2(true)
			end
		end)
	end

	local list = {}
	fn(list, data, data2)

	local sections = {}

	if #data > 0 then
		table.insert(sections, {
			data = data,
			title = localization.fromContactsText,
			sectionNumber = #sections + 1,
		})
	end

	if #data2 > 0 then
		table.insert(sections, {
			data = data2,
			title = localization.inviteToRobloxText,
			sectionNumber = #sections + 1,
		})
	end

	local function fn3(): boolean -- 3 equivalent calls inferred from this helper
		return #props.matchedContacts + #props.deviceContacts == 0
	end

	local function renderItem(p)
		local item = p.item
		if item.isSectionDivider then
			local flag = p.index ~= 1
			return Roact.createElement("Frame", {
				BackgroundTransparency = 1,
				Size = UDim2.new(1, 0, 0, 24),
			}, {
				divider = Roact.createElement("Frame", {
					Size = UDim2.new(1, 0, 0, 1),
					Position = UDim2.new(0, 0, if flag then 0.5 else 0.5, 0),
					BorderSizePixel = 0,
					BackgroundColor3 = style.Theme.Divider.Color,
					BackgroundTransparency = style.Theme.Divider.Transparency,
				}),
			})
		end
		if item.isMatchedContact then
			return Roact.createElement(ContactsListEntry, {
				contactName = item.contactName,
				contactId = item.contactId,
				contextualInfo = localization.fromContactsText,
				hasDivider = true,
				hasSentRequest = item.hasSentRequest,
				requestFriendship = props.requestFriendship,
				openProfilePeekView = props.openProfilePeekView,
				headshotThumbnailUrl = item.headshotThumbnailUrl,
				avatarThumbnailUrl = item.avatarThumbnailUrl,
			})
		end
		return Roact.createElement(ContactsListInviteEntry, {
			contactName = item.contactName,
			deviceContactId = item.deviceContactId,
			hasDivider = true,
			phoneNumber = item.phoneNumber,
			hasSentRequest = item.hasSentRequest,
		})
	end

	local function fn4(p)
		if p.section then
			return Roact.createElement("Frame", {
				BackgroundTransparency = 1,
				Size = UDim2.new(1, 0, 0, 0),
			}, {
				layout = Roact.createElement("UIListLayout", {
					SortOrder = Enum.SortOrder.LayoutOrder,
					FillDirection = Enum.FillDirection.Vertical,
				}),
				padding = if p.section.sectionNumber ~= 1
					then Roact.createElement("Frame", {
						Size = UDim2.new(1, 0, 0, 24), BackgroundTransparency = 1, LayoutOrder = 1,
					})
					else nil,
				Roact.createElement("Frame", {
					LayoutOrder = 2,
					Size = UDim2.new(1, 0, 0, 24),
					BackgroundTransparency = 1,
				}, {
					sectionHeaderTextLabel = Roact.createElement(StyledTextLabel, {
						fontStyle = style.Font.Header2,
						colorStyle = style.Theme.TextDefault,
						text = p.section.title or "",
					}),
				}),
			})
		end
		return Roact.createElement("Frame", {
			BackgroundTransparency = 1,
			Size = UDim2.new(1, 0, 0, 24),
		}, {
			divider = Roact.createElement("Frame", {
				Size = UDim2.new(1, 0, 0, 1),
				Position = UDim2.new(0, 0, 0.5, 0),
				BorderSizePixel = 0,
				BackgroundColor3 = style.Theme.Divider.Color,
				BackgroundTransparency = style.Theme.Divider.Transparency,
			}),
		})
	end

	local function fn5(localization)
		if props.isFetching then
			return {
				{
					buttonType = ButtonType.PrimarySystem,
					props = {
						isLoading = true,
						onActivated = Dash.noop,
					},
				},
			}
		end
		if props.showAddFriendsButton and fn3() then -- inferred equivalent call
			if isRemoveCloseButtonExperimentEnabled then
				return {
					{
						buttonType = ButtonType.PrimarySystem,
						props = {
							onActivated = props.onAddFriendsActivated,
							text = localization.goToAddFriends,
						},
					},
				}
			end
			return {
				{
					buttonType = ButtonType.PrimarySystem,
					props = {
						onActivated = props.onAddFriendsActivated,
						text = localization.goToAddFriends,
					},
				},
				{
					buttonType = ButtonType.Secondary,
					props = {
						onActivated = onActivated,
						text = localization.closeModal,
					},
				},
			}
		end

		if isRemoveCloseButtonExperimentEnabled then
			return {}
		end
		return {
			{
				buttonType = ButtonType.PrimarySystem,
				props = {
					onActivated = onActivated,
					text = localization.closeModal,
				},
			},
		}
	end

	local y = UserInputService.StatusBarSize.Y

	local isVisible = ContactsSyncWarningMessage.useIsVisible()

	local children = {
		layout = Roact.createElement("UIListLayout", {
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			SortOrder = Enum.SortOrder.LayoutOrder,
			FillDirection = Enum.FillDirection.Vertical,
		}),
		contactsSyncWarning =
			if isVisible then React.createElement(ContactsSyncWarningMessage.Component, { layoutOrder = -1 }) else nil,
	}

	local ref = React.createRef()

	local function textChangeCallback(p)
		setState(p)
	end

	local contactsList
	if #list ~= 0 then
		contactsList = Roact.createElement(SectionList, {
			ref = ref,
			sections = sections,
			renderSectionHeader = if #data > 0 then fn4 else nil,
			renderItem = renderItem,
			initialNumToRender = 15,
			CanvasSize = UDim2.new(1, 0, 0, #list * 73),
			contentContainerStyle = {
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
			},
			style = {
				BackgroundTransparency = 1,
				ScrollBarThickness = 0,
				LayoutOrder = 8,
				Size = UDim2.new(
					1,
					0,
					1,
					-80 - (isRemoveCloseButtonExperimentEnabled and 0 or 48) - 36 - 16
				),

				ElasticBehavior = Enum.ElasticBehavior.Always,
			},
		})
	else
		contactsList = Roact.createElement(ContactsEmptyList, {
			errorTextKey = TextKeys.NO_RESULTS,
			layoutOrder = 8,
		})
	end

	local v3 = {
		layout = Roact.createElement("UIListLayout", {
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			SortOrder = Enum.SortOrder.LayoutOrder,
			FillDirection = Enum.FillDirection.Vertical,
		}),
		contactsSyncWarning =
			if isVisible then React.createElement(ContactsSyncWarningMessage.Component, { layoutOrder = -1 }) else nil,

		spacer1 = if isVisible
			then nil
			else Roact.createElement("Frame", {
				Size = UDim2.new(1, 0, 0, 24),
				BackgroundTransparency = 1,
				LayoutOrder = 1,
			}),
		descriptionFrame = if isVisible
			then nil
			else Roact.createElement("Frame", {
				Size = UDim2.new(1, 0, 0, 80),
				BackgroundTransparency = 1,
				LayoutOrder = 2,
			}, {
				textLayout = Roact.createElement("UIListLayout", {
					HorizontalAlignment = if FFlagQRCodeCopyUpdates and state2
						then Enum.HorizontalAlignment.Left
						else Enum.HorizontalAlignment.Center,
					VerticalAlignment = Enum.VerticalAlignment.Center,
					SortOrder = Enum.SortOrder.LayoutOrder,
				}),
				descriptionText = Roact.createElement(StyledTextLabel, {
					text = if FFlagQRCodeCopyUpdates and state2
						then localization.contactsListTFEducationBlurb
						else localization.contactsListBlurb,
					automaticSize = Enum.AutomaticSize.Y,
					colorStyle = style.Theme.TextDefault,
					fontStyle = style.Font.Body,
					lineHeight = 1,
					size = UDim2.new(1, 0, 0, 0),
					maxSize = Vector2.new(0, 80),
					textXAlignment = if FFlagQRCodeCopyUpdates and state2
						then Enum.TextXAlignment.Left
						else Enum.TextXAlignment.Center,
					textYAlignment = Enum.TextYAlignment.Center,
					layoutOrder = 1,
				}),
				LearnMoreWebLink = appPolicy and React.createElement(InputLabel, {
					LayoutOrder = 2,
					tag = "auto-y size-full-0",
					RichText = true,
					Text = `<u>{localization.learnMore}</u>`,
					size = InputLabelSize.Large,
					onActivated = onActivated2,
				}),
			}),

		spacer2 = if isVisible
			then nil
			else Roact.createElement("Frame", {
				Size = UDim2.new(1, 0, 0, 24),
				BackgroundTransparency = 1,
				LayoutOrder = 3,
			}),

		searchBarContainer = Roact.createElement(ContactsListSearchBar, {
			height = 36,
			layoutOrder = 4,
			textChangeCallback = textChangeCallback,
		}),

		spacer4 = Roact.createElement("Frame", {
			Size = UDim2.new(1, 0, 0, 16),
			BackgroundTransparency = 1,
			LayoutOrder = 7,
		}),

		contactsList = contactsList,
	}

	if props.isFetching then
		for _, layoutOrder in { 1, 2, 3 } do
			children["glimmer" .. layoutOrder] = Roact.createElement(ContactsGlimmer, {
				layoutOrder = layoutOrder,
			})
		end
	elseif props.hasUploadError and fn3() then -- inferred equivalent call
		children.errorModal = Roact.createElement(ContactsUploadErrorModal)
	elseif fn3() then -- inferred equivalent call
		children.emptyList = Roact.createElement(ContactsEmptyList)
	else
		children = v3
	end

	return Roact.createElement(FullPageModal, {
		title = localization.connectWithFriends,
		screenSize = props.screenSize,
		marginSize = 0,
		distanceFromTop = y,
		onCloseClicked = onCloseClicked,
		buttonStackProps = {
			buttons = fn5(localization),
			buttonHeight = if isRemoveCloseButtonExperimentEnabled then 0 else 48,
			forcedFillDirection = Enum.FillDirection.Vertical,
		},
	}, {
		hpm = Roact.createElement(HorizontalPageMargin, {
			size = UDim2.new(1, 0, 1, 0),
			position = UDim2.new(0, 0, 0, 0),
			backgroundTransparency = 1,
		}, {
			contentFrame = Roact.createElement("Frame", {
				Size = UDim2.fromScale(1, 1),
				BackgroundTransparency = 1,
			}, children),
			gradientFrame = Roact.createElement("Frame", {
				Position = UDim2.new(0, 0, 1, if isRemoveCloseButtonExperimentEnabled then 0 else -24),
				Size = UDim2.new(1, 0, 0, 24),
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BackgroundTransparency = 0,
				BorderSizePixel = 0,
				ZIndex = 2,
			}, {
				gradient = Roact.createElement("UIGradient", {
					Rotation = 270,
					Color = ColorSequence.new({
						ColorSequenceKeypoint.new(0, style.Theme.BackgroundUIDefault.Color),
						ColorSequenceKeypoint.new(1, style.Theme.BackgroundUIDefault.Color),
					}),
					Transparency = NumberSequence.new({
						NumberSequenceKeypoint.new(0, 0),
						NumberSequenceKeypoint.new(1, 1),
					}),
				}),
			}),
		}),
	})
end

return ContactsList