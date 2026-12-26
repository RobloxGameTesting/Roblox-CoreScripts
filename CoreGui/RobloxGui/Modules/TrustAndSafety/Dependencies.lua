local CorePackages = game:GetService("CorePackages")

local InGameMenu = script.Parent.Parent.InGameMenu

local defineFastFlag = game:DefineFastFlag("SwitchTnSTranslationsPackage", false)

return {
	BarOnTopScrollingFrame = InGameMenu.Components.BarOnTopScrollingFrame,
	Divider = InGameMenu.Components.Divider,
	FocusHandler = InGameMenu.Components.Connection.FocusHandler,
	ThemedTextLabel = InGameMenu.Components.ThemedTextLabel,
	PlayerCell = InGameMenu.Components.PlayerCell,
	GameIcon = InGameMenu.Components.GameIcon,
	PlayerSearchPredicate = InGameMenu.Utility.PlayerSearchPredicate,
	SearchBar = InGameMenu.Components.SearchBar,
	Localization = if defineFastFlag
		then require(CorePackages.Workspace.Packages.InExperienceLocales).Localization
		else require(InGameMenu.Localization.Localization),
	LocalizationProvider = InGameMenu.Localization.LocalizationProvider,
	withLocalization = InGameMenu.Localization.withLocalization,
	playerInterface = script.Parent.Parent.Interfaces.playerInterface,
}