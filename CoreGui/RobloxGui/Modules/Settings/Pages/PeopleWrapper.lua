local CoreGui = game:GetService("CoreGui")
local CorePackages = game:GetService("CorePackages")
local LocalizationService = game:GetService("LocalizationService")
local RobloxGui = CoreGui:WaitForChild("RobloxGui")
local Modules = RobloxGui.Modules

local React = require(CorePackages.Packages.React)
local ReactRoblox = require(CorePackages.Packages.ReactRoblox)

local FFlagRefactorPeoplePage = require(Modules.Settings.Flags.FFlagRefactorPeoplePage)

local Chrome = RobloxGui.Modules.Chrome
local chromeEnabled = require(CorePackages.Workspace.Packages.Chrome).Enabled()
local LocalStore = if chromeEnabled then require(Chrome.ChromeShared.Service.LocalStore) else nil

local Localization = require(CorePackages.Workspace.Packages.InExperienceLocales).Localization
local LocalizationProvider = require(CorePackages.Workspace.Packages.Localization).LocalizationProvider
local Signals = require(CorePackages.Packages.Signals)
local SignalsReact = require(CorePackages.Packages.SignalsReact)
local SettingsPageFactory = require(Modules.Settings.SettingsPageFactory)
local SettingsShowSignal = require(CorePackages.Workspace.Packages.CoreScriptsCommon).SettingsShowSignal
local localization = Localization.new(LocalizationService.RobloxLocaleId)
local BuilderIcons = require(CorePackages.Packages.BuilderIcons)
local BlockingModalScreen = require(Modules.Settings.Components.Blocking.BlockingModalScreen)
local uiblox = BuilderIcons.Migration.uiblox
local PeopleService = require(CorePackages.Workspace.Packages.PeopleService)
local InExperienceSideSheet = require(CorePackages.Workspace.Packages.InExperienceSideSheet)
local FFlagKeepSideSheetOpenBesideMenu = InExperienceSideSheet.Flags.FFlagKeepSideSheetOpenBesideMenu
local FFlagSideSheetOpenPeoplePage = InExperienceSideSheet.Flags.FFlagSideSheetOpenPeoplePage

local FFlagDeferPeoplePageContentsBesideSideSheet = InExperienceSideSheet.Flags.FFlagDeferPeoplePageContentsBesideSideSheet

local FocusNavigationUtils = require(CorePackages.Workspace.Packages.FocusNavigationUtils)
local FocusRoot = FocusNavigationUtils.FocusRoot
local FocusNavigableSurfaceIdentifierEnum = FocusNavigationUtils.FocusNavigableSurfaceIdentifierEnum
local CoreScriptsRootProvider = require(CorePackages.Workspace.Packages.CoreScriptsRoactCommon).CoreScriptsRootProvider

local Constants
if FFlagRefactorPeoplePage() then
	Constants = require(CorePackages.Workspace.Packages.PeopleReactView).Constants
end

local Flags = PeopleService.getService("Flags")
local GetFFlagAddPeoplePageCardLayout = Flags.GetFFlagAddPeoplePageCardLayout

local root
local signal, fn = Signals.createSignal(false)

local function PeopleFocusRoot(props)
	return React.createElement(FocusRoot, {
		surfaceIdentifier = FocusNavigableSurfaceIdentifierEnum.RouterView,
		isAutoFocusRoot = false,
	}, props.children)
end

local function createPeoplePage()
	local PeopleReactView = require(CorePackages.Workspace.Packages.PeopleReactView)
	local peopleReactView = PeopleReactView.PeopleReactView
	local sideSheetFocusContext = PeopleReactView.SideSheetFocusContext
	local peoplePagePlaceholder = PeopleReactView.PeoplePagePlaceholder
	local PeopleService = require(CorePackages.Workspace.Packages.PeopleService)
	local newPage = SettingsPageFactory:CreateNewPage()

	newPage.TabHeader.Name = Constants.PEOPLEPAGE.TAB_HEADER.NAME
	newPage.Page.Name = Constants.PEOPLEPAGE.PAGE_ID
	local entry = uiblox[Constants.PEOPLEPAGE.TAB_HEADER.ICON]
	newPage.TabHeader.TabLabel.Icon.Text = entry.name
	newPage.TabHeader.TabLabel.Icon.FontFace = BuilderIcons.Font[entry.variant]
	newPage.TabHeader.TabLabel.Title.Text = localization:Format(Constants.PEOPLEPAGE.TAB_HEADER.TEXT)

	local SettingsHubService = PeopleService.getService("SettingsHubService")
	SettingsHubService.register(newPage)

	function newPage:CreateMenuButtonsContainer()
		SettingsHubService.setShowMenuButtonsContainer(true)
	end

	function newPage:UnmountMenuButtonsContainer()
		SettingsHubService.setShowMenuButtonsContainer(false)
	end

	local function createReactTree()
		if root then
			return
		end

		local scrollingFrame = newPage.Page:FindFirstAncestorWhichIsA("ScrollingFrame")

		local function PeopleConditionalView()
			local signalState = SignalsReact.useSignalState(signal)

			local signalState2
			if FFlagSideSheetOpenPeoplePage or FFlagKeepSideSheetOpenBesideMenu then
				signalState2 = SignalsReact.useSignalState(InExperienceSideSheet.getSideSheetVisibility)
			else
				signalState2 = false
			end

			local signalState3
			if FFlagSideSheetOpenPeoplePage then
				signalState3 = SignalsReact.useSignalState(InExperienceSideSheet.getDidSideSheetOpenWithPeoplePage)
			else
				signalState3 = false
			end

			local signalState4
			if FFlagKeepSideSheetOpenBesideMenu then
				signalState4 = SignalsReact.useSignalState(InExperienceSideSheet.getIsMenuShownBesideSideSheet)
			else
				signalState4 = false
			end

			local value = signalState2 and (signalState3 or signalState4)

			local v = not FFlagDeferPeoplePageContentsBesideSideSheet
				or InExperienceSideSheet.useDeferUntilSideSheetSettled(
					signalState,
					signalState2 and signalState3
				)

			local people

			if signalState then
				local createElement = React.createElement

				local props = {}
				local children

				if FFlagDeferPeoplePageContentsBesideSideSheet and not v then
					children = {
						Placeholder = React.createElement(peoplePagePlaceholder, {
							minimumCardWidth = Constants.PEOPLEPAGE.PEOPLE_CARDS.SIDE_SHEET_MINIMUM_CARD_WIDTH,
							peoplePageLayout = if GetFFlagAddPeoplePageCardLayout()
								then UserSettings().GameSettings.PeoplePageLayout
								else nil,
						}),
					}
				else
					children = {
						LocalizationProvider = React.createElement(
							LocalizationProvider,
							{ localization = localization },
							{
								FocusRoot = React.createElement(PeopleFocusRoot, {}, {
									PeopleReactView = React.createElement(peopleReactView, {
										blockingModalScreen = BlockingModalScreen,
										blockingFlags = {},
										scrollingFrame = scrollingFrame,
										chromeEnabled = chromeEnabled,
										getUniversesExposedTo = if GetFFlagAddPeoplePageCardLayout() and LocalStore
											then LocalStore.getUniversesExposedTo
											else nil,

										addUniverseToExposureList = if GetFFlagAddPeoplePageCardLayout() and LocalStore
											then LocalStore.addUniverseToExposureList
											else nil,

										minimumCardWidth = if (FFlagSideSheetOpenPeoplePage or FFlagKeepSideSheetOpenBesideMenu) and value
											then Constants.PEOPLEPAGE.PEOPLE_CARDS.SIDE_SHEET_MINIMUM_CARD_WIDTH
											else nil,
									}),
								}),
							}
						),
					}
				end

				people = createElement(CoreScriptsRootProvider, props, children)
			else
				people = nil
			end
			if (FFlagSideSheetOpenPeoplePage or FFlagKeepSideSheetOpenBesideMenu) and people then
				people = React.createElement(sideSheetFocusContext.Provider, { value = value }, {
					People = people,
				})
			end

			return people
		end

		root = ReactRoblox.createRoot(newPage.Page)
		if root then
			root:render(React.createElement(PeopleConditionalView))
		end
	end

	newPage.Displayed.Event:Connect(function()
		if not signal(false) then
			createReactTree()
			fn(true)
		end
		local menuContainer = newPage.Page:FindFirstAncestor("MenuContainer")
		if menuContainer then
			local bottomButtonFrame = menuContainer:FindFirstChild("BottomButtonFrame", true)
			if bottomButtonFrame then
				bottomButtonFrame.SelectionBehaviorUp = Enum.SelectionBehavior.Escape
			end
		end
	end)
	SettingsShowSignal:connect(function(flag)
		if not flag then
			fn(false)
		end
	end)

	newPage.Page.Size = UDim2.new(1, 0, 0, 0)
	newPage.Page.AutomaticSize = Enum.AutomaticSize.Y

	return newPage
end

if FFlagRefactorPeoplePage() then
	return createPeoplePage()
end
return require(Modules.Settings.Pages.Players)