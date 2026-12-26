local makeConfigurable = require(script.Core.Config.makeConfigurable)
local UIBloxDefaultConfig = require(script.UIBloxDefaultConfig)

local createLazyComponent = require(script.Utility.createLazyComponent)

local Fonts = require(script.App.Style.Fonts)
local ImagesTypes = require(script.App.ImageSet.ImagesTypes)
local StyleTypes = require(script.App.Style.StyleTypes)
local ResponsiveLayoutConfigReader = require(script.Core.Layout.Responsive.ResponsiveLayoutConfigReader)
local Overlay = require(script.App.Dialog.Overlay.Overlay)
local ControlState = require(script.Core.Control.Enum.ControlState)

local React = require(script.Parent.React)

local function initializeLibrary(p)
	local strict = require(script.Utility.strict)

	local function lazify(fn) -- 81 equivalent calls inferred from this helper
		return (createLazyComponent(fn))
	end

	local v = {}

	v.Core = strict({
		Layout = strict({
			Responsive = strict({
				ResponsiveLayoutProvider = require(script.Core.Layout.Responsive.ResponsiveLayoutProvider),
				useResponsiveLayout = require(script.Core.Layout.Responsive.useResponsiveLayout),
			}),
			Grid = strict({
				withGridConfig_DEPRECATED = require(script.Core.Layout.Grid.withGridConfig_DEPRECATED),
			}),
			LayerCollector = strict({
				LayerCollectorProvider = require(script.Core.Layout.LayerCollector.LayerCollectorProvider),
				useLayerCollector = require(script.Core.Layout.LayerCollector.useLayerCollector),
			}),
		}),

		Animation = strict({
			withAnimation = require(script.Core.Animation.withAnimation),
		}),

		ImageSet = strict({
			ImageSetButton = require(script.Core.ImageSet.ImageSetComponent).Button,
			ImageSetLabel = require(script.Core.ImageSet.ImageSetComponent).Label,
			Validator = strict({
				validateImage = require(script.Core.ImageSet.Validator.validateImage),
			}),
		}),

		Control = strict({
			Enum = strict({ ControlState = ControlState }),
			Interactable = lazify(function() -- inferred equivalent call
				return require(script.Core.Control.Interactable)
			end),
			StateLayer = lazify(function() -- inferred equivalent call
				return require(script.Core.Control.StateLayer)
			end),

			FeedbackManagerInjectionContext = require(script.Core.Control.FeedbackManagerInjectionContext),
		}),

		Style = strict({
			Provider = require(script.Core.Style.StyleProvider),
			withStyle = require(script.Core.Style.withStyle),
			useStyle = require(script.Core.Style.useStyle),
			useTextSizeOffset = require(script.Core.Style.useTextSizeOffset),
			withTextSizeOffset = require(script.Core.Style.withTextSizeOffset),
			useStyleMetadata = require(script.Core.Style.useStyleMetadata),
		}),

		VR = strict({
			Panel3D = lazify(function() -- inferred equivalent call
				return require(script.Core.VR.Panel3D)
			end),
			Constants = require(script.Core.VR.Constants),
			PointerOverlay = lazify(function() -- inferred equivalent call
				return require(script.Core.VR.PointerOverlay)
			end),
		}),

		Text = strict({
			ExpandableText = strict({
				GetCanExpand = require(script.Core.Text.ExpandableText.ExpandableTextUtils).getCanExpand,
			}),
			GetTextSize = require(script.Core.Text.GetTextSize),
			EmojiTextLabel = lazify(function() -- inferred equivalent call
				return require(script.Core.Text.EmojiTextLabel.EmojiTextLabel)
			end),
		}),

		Enums = strict({
			InputType = require(script.Enums.InputType),
		}),
	})

	v.Common = strict({
		Style = strict({
			ColorSystem = require(script.Common.Style.ColorSystem),
		}),
	})

	v.App = strict({
		Context = strict({
			ContentProvider = require(script.App.Context.ContentProvider),
		}),

		ImageSet = strict({
			Images = require(script.App.ImageSet.Images),
			getIconSize = require(script.App.ImageSet.getIconSize),
			getIconSizeUDim2 = require(script.App.ImageSet.getIconSizeUDim2),
			Enum = strict({
				IconSize = require(script.App.ImageSet.Enum.IconSize),
			}),
		}),

		Bar = strict({
			HeaderBar = lazify(function() -- inferred equivalent call
				return require(script.App.Bar.HeaderBar)
			end),
			FullscreenTitleBar = lazify(function() -- inferred equivalent call
				return require(script.App.Bar.FullscreenTitleBar)
			end),
			ControllerBar = lazify(function() -- inferred equivalent call
				return require(script.App.Bar.ControllerBar)
			end),
		}),

		Button = strict({
			Enum = strict({
				ButtonType = require(script.App.Button.Enum.ButtonType),
				StandardButtonSize = require(script.Core.Button.Enum.StandardButtonSize),
			}),
			Button = lazify(function() -- inferred equivalent call
				return require(script.App.Button.Button)
			end),
			ButtonStack = lazify(function() -- inferred equivalent call
				return require(script.App.Button.ButtonStack)
			end),
			TextButton = lazify(function() -- inferred equivalent call
				return require(script.App.Button.TextButton)
			end),
			LinkButton = lazify(function() -- inferred equivalent call
				return require(script.App.Button.LinkButton)
			end),
			IconButton = lazify(function() -- inferred equivalent call
				return require(script.App.Button.IconButton)
			end),
			ActionBar = lazify(function() -- inferred equivalent call
				return require(script.App.Button.ActionBar)
			end),
			UtilityActionIcon = lazify(function() -- inferred equivalent call
				return require(script.App.Button.UtilityActionIcon)
			end),
			ComboButton = lazify(function() -- inferred equivalent call
				return require(script.App.Button.ComboButton)
			end),
		}),

		Cell = strict({
			Small = strict({
				SelectionGroup = strict({
					SmallRadioButtonGroup = lazify(function() -- inferred equivalent call
						return require(script.App.Cell.Small.SelectionGroup.SmallRadioButtonGroup)
					end),
				}),
			}),
		}),

		Text = strict({
			ExpandableTextArea = lazify(function() -- inferred equivalent call
				return require(script.App.Text.ExpandableTextArea.ExpandableTextArea)
			end),
			StyledTextLabel = lazify(function() -- inferred equivalent call
				return require(script.App.Text.StyledTextLabel)
			end),
		}),

		Loading = strict({
			Enum = strict({
				RetrievalStatus = require(script.App.Loading.Enum.RetrievalStatus),
				LoadingStrategy = require(script.App.Loading.Enum.LoadingStrategy),
			}),
			LoadableImage = lazify(function() -- inferred equivalent call
				return require(script.App.Loading.LoadableImage)
			end),
		}),

		InputButton = strict({
			RadioButtonList = lazify(function() -- inferred equivalent call
				return require(script.App.InputButton.RadioButtonList)
			end),
		}),

		Container = strict({
			Enum = strict({
				ScrollBarType = require(script.App.Container.Enum.ScrollBarType),
			}),
			Carousel = strict({
				FreeFlowCarousel = lazify(function() -- inferred equivalent call
					return require(script.App.Container.Carousel.FreeFlowCarousel)
				end),
			}),
			Grid = strict({
				ResponsiveGrid = lazify(function() -- inferred equivalent call
					return require(script.App.Container.Grid.ResponsiveGrid)
				end),
			}),
			VerticalScrollView = lazify(function() -- inferred equivalent call
				return require(script.App.Container.VerticalScrollView)
			end),
			VerticalScrollViewWithMargin = require(script.App.Container.VerticalScrollViewWithMargin),
			getPageMargin = require(script.App.Container.getPageMargin),
			LoadingStateContainer = lazify(function() -- inferred equivalent call
				return require(script.App.Container.LoadingStateContainer)
			end),
			LoadingStatePage = lazify(function() -- inferred equivalent call
				return require(script.App.Container.LoadingStatePage)
			end),
			HorizontalPageMargin = lazify(function() -- inferred equivalent call
				return require(script.App.Container.HorizontalPageMargin)
			end),
		}),

		Slider = strict({
			ContextualSlider = lazify(function() -- inferred equivalent call
				return require(script.App.Slider.ContextualSlider)
			end),
			SystemSlider = lazify(function() -- inferred equivalent call
				return require(script.App.Slider.SystemSlider)
			end),
		}),

		Emoji = strict({
			Enum = strict({
				Emoji = require(script.Core.Emoji.Enum.Emoji),
			}),
		}),

		Grid = strict({
			GridView = lazify(function() -- inferred equivalent call
				return require(script.App.Grid.GridView)
			end),
			GridMetrics = require(script.App.Grid.GridMetrics),
			DefaultMetricsGridView = lazify(function() -- inferred equivalent call
				return require(script.App.Grid.DefaultMetricsGridView)
			end),
		}),

		Tile = strict({
			MenuTile = lazify(function() -- inferred equivalent call
				return require(script.App.Tile.MenuTile.MenuTile)
			end),
			PlayerTile = lazify(function() -- inferred equivalent call
				return require(script.App.Tile.PlayerTile.PlayerTile)
			end),
			ExperienceTileV3 = lazify(function() -- inferred equivalent call
				return require(script.App.Tile.SplitTile.ExperienceTile.ExperienceTileV3)
			end),
			AspectRatioModeEnum = require(script.App.Tile.SplitTile.ExperienceTile.Enum.AspectRatioMode),
			getExperienceTileRelativeHeight = require(
				script.App.Tile.SplitTile.ExperienceTile.getExperienceTileRelativeHeight
			),
			ExperienceActionRow = lazify(function() -- inferred equivalent call
				return require(script.App.Tile.SplitTile.ExperienceTile.ExperienceActionRow)
			end),
			VerticalTile = lazify(function() -- inferred equivalent call
				return require(script.App.Tile.SplitTile.VerticalTile.VerticalTile)
			end),
			VerticalTileThumbnail = lazify(function() -- inferred equivalent call
				return require(script.App.Tile.SplitTile.VerticalTile.VerticalTileThumbnail)
			end),
			ExperienceTileMetadata = strict({
				SocialProofFooter = lazify(function() -- inferred equivalent call
					return require(script.App.Tile.ExperienceTileMetadata.SocialProofFooter)
				end),
				CoPlayFooter = lazify(function() -- inferred equivalent call
					return require(script.App.Tile.ExperienceTileMetadata.CoPlayFooter)
				end),
				TextFooter = lazify(function() -- inferred equivalent call
					return require(script.App.Tile.ExperienceTileMetadata.TextFooter)
				end),
			}),
		}),

		Dialog = strict({
			Modal = strict({
				FullPageModal = lazify(function() -- inferred equivalent call
					return require(script.App.Dialog.Modal.FullPageModal)
				end),
				getPartialPageModalMiddleContentWidth = require(
					script.App.Dialog.Modal.getPartialPageModalMiddleContentWidth
				),
				PartialPageModal = lazify(function() -- inferred equivalent call
					return require(script.App.Dialog.Modal.PartialPageModal)
				end),
				EducationalModal = lazify(function() -- inferred equivalent call
					return require(script.App.Dialog.Modal.EducationalModal)
				end),
				ModalWindow = lazify(function() -- inferred equivalent call
					return require(script.App.Dialog.Modal.ModalWindow)
				end),
			}),
			Alert = strict({
				InteractiveAlert = lazify(function() -- inferred equivalent call
					return require(script.App.Dialog.Alert.InteractiveAlert)
				end),
				LoadingAlert = lazify(function() -- inferred equivalent call
					return require(script.App.Dialog.Alert.LoadingAlert)
				end),
			}),
			Enum = strict({
				CloseButtonIcon = require(script.App.Dialog.Modal.Enum.CloseButtonIcon),
				TooltipOrientation = require(script.App.Dialog.Tooltip.Enum.TooltipOrientation),
			}),
			Toast = lazify(function() -- inferred equivalent call
				return require(script.App.Dialog.Toast.Toast)
			end),
			Tooltip = lazify(function() -- inferred equivalent call
				return require(script.App.Dialog.Tooltip.Tooltip)
			end),
			TooltipV2 = require(script.App.Dialog.TooltipV2.Controllers),
			TooltipCallout = lazify(function() -- inferred equivalent call
				return require(script.App.Dialog.TooltipV2.TooltipCallout)
			end),
			TooltipOrientation = require(script.App.Dialog.Tooltip.Enum.TooltipOrientation),
			Overlay = Overlay,
		}),

		Constant = strict({
			IconSize = require(script.App.Constant.IconSize),
		}),

		Style = strict({
			AppStyleProvider = require(script.App.Style.AppStyleProvider),
			Colors = require(script.App.Style.Colors),
			Constants = require(script.App.Style.Constants),
			Themes = {
				DarkTheme = require(script.App.Style.Themes.DarkTheme),
				LightTheme = require(script.App.Style.Themes.LightTheme),
			},
			Tokens = require(script.App.Style.Tokens),
		}),

		Indicator = strict({
			Badge = lazify(function() -- inferred equivalent call
				return require(script.App.Indicator.Badge)
			end),
			EmptyState = lazify(function() -- inferred equivalent call
				return require(script.App.Indicator.EmptyState)
			end),
			Enum = strict({
				BadgeStates = require(script.App.Indicator.Enum.BadgeStates),
				BadgeVariant = require(script.App.Indicator.Enum.BadgeVariant),
				VoteStates = require(script.App.Indicator.Enum.VoteStates),
			}),
			PlayerContext = require(script.App.Indicator.PlayerContext),
			PlayerCount = lazify(function() -- inferred equivalent call
				return require(script.App.Indicator.PlayerCount)
			end),
			RateCount = lazify(function() -- inferred equivalent call
				return require(script.App.Indicator.RateCount)
			end),
			StatWidget = lazify(function() -- inferred equivalent call
				return require(script.App.Indicator.StatWidget)
			end),
			StatGroup = lazify(function() -- inferred equivalent call
				return require(script.App.Indicator.StatGroup)
			end),
			PlayerName = lazify(function() -- inferred equivalent call
				return require(script.App.Indicator.PlayerName)
			end),
		}),

		Menu = strict({
			BaseMenu = lazify(function() -- inferred equivalent call
				return require(script.App.Menu.BaseMenu)
			end),
			ContextualMenu = lazify(function() -- inferred equivalent call
				return require(script.App.Menu.ContextualMenu)
			end),

			MenuDirection = require(script.App.Menu.MenuDirection),

			DropdownMenu = lazify(function() -- inferred equivalent call
				return require(script.App.Menu.DropdownMenu)
			end),

			KeyLabel = lazify(function() -- inferred equivalent call
				return require(script.App.Menu.KeyLabel.KeyLabel)
			end),
			KeyLabelUtilities = require(script.App.Menu.KeyLabel.Utilities),
		}),

		Control = strict({
			SegmentedControl = lazify(function() -- inferred equivalent call
				return require(script.App.Control.SegmentedControl)
			end),
			Pill = lazify(function() -- inferred equivalent call
				return require(script.App.Control.Pill.Pill)
			end),
			Pillv2 = lazify(function() -- inferred equivalent call
				return require(script.App.Control.Pill.Pillv2)
			end),
			Slot = strict({
				SlotTray = lazify(function() -- inferred equivalent call
					return require(script.App.Control.Slot.SlotTray)
				end),
			}),
			PillGroup = lazify(function() -- inferred equivalent call
				return require(script.App.Control.Pill.PillGroup)
			end),
		}),

		Navigation = strict({
			Enum = strict({
				Placement = require(script.App.Navigation.Enum.Placement),
				NavigationBarAlignment = require(script.App.Navigation.Enum.NavigationBarAlignment),
				NavigationRailAlignment = require(script.App.Navigation.Enum.NavigationRailAlignment),
				NavigationTabLayout = require(script.App.Navigation.Enum.NavigationTabLayout),
			}),
			SystemBar = lazify(function() -- inferred equivalent call
				return require(script.App.Navigation.SystemBar)
			end),
			NavigationBar = lazify(function() -- inferred equivalent call
				return require(script.App.Navigation.NavigationBar)
			end),
			NavigationRailV2 = lazify(function() -- inferred equivalent call
				return require(script.App.Navigation.NavigationRailV2)
			end),
			NavigationTab = require(script.App.Navigation.NavigationTab),
			PrimaryNavBar = strict({
				IconTabGroup = lazify(function() -- inferred equivalent call
					return require(script.App.Navigation.PrimaryNavBar.IconTabGroup)
				end),
			}),
			ShortcutBar = lazify(function() -- inferred equivalent call
				return require(script.App.Navigation.ShortcutBar.ShortcutBar)
			end),
			Shortcut = lazify(function() -- inferred equivalent call
				return require(script.App.Navigation.ShortcutBar.Shortcut)
			end),
		}),

		SelectionImage = strict({
			SelectionCursorProvider = require(script.App.SelectionImage.SelectionCursorProvider),
			CursorKind = require(script.App.SelectionImage.CursorKind),
			withSelectionCursorProvider = require(script.App.SelectionImage.withSelectionCursorProvider),
			useSelectionCursor = require(script.App.SelectionImage.useSelectionCursor),
		}),

		SelectionCursor = strict({
			CursorProvider = require(script.App.SelectionCursor.CursorProvider),
			useCursor = require(script.App.SelectionCursor.useCursor),
			useCursorByType = require(script.App.SelectionCursor.useCursorByType),
			CursorType = require(script.App.SelectionCursor.CursorType),
		}),

		Table = strict({
			ListTable = lazify(function() -- inferred equivalent call
				return require(script.App.Table.ListTable)
			end),
			ScrollingListTable = lazify(function() -- inferred equivalent call
				return require(script.App.Table.ScrollingListTable)
			end),
			Cell = lazify(function() -- inferred equivalent call
				return require(script.App.Table.Cell)
			end),
			CellHeadDetail = lazify(function() -- inferred equivalent call
				return require(script.App.Table.CellHeadDetail)
			end),
			CellTailDescription = lazify(function() -- inferred equivalent call
				return require(script.App.Table.CellTailDescription)
			end),
		}),

		Input = strict({
			TextField = lazify(function() -- inferred equivalent call
				return require(script.App.Input.TextField)
			end),
		}),
	})

	v.UnitTestHelpers = {
		MockContentProvider = require(script.UnitTestHelpers.MockContentProvider),
	}

	v.Style = {
		Provider = v.Core.Style.Provider,
		withStyle = v.Core.Style.withStyle,
		Validator = {
			validateStyle = require(script.App.Style.Validator.validateStyle),
			validateFontInfo = require(script.Core.Style.Validator.validateFontInfo),
			validateTypographyInfo = require(script.Core.Style.Validator.validateTypographyInfo),
			validateColorInfo = require(script.Core.Style.Validator.validateColorInfo),
		},

		Context = require(script.Core.Style.StyleContext),
	}

	v.AccordionView = lazify(function() -- inferred equivalent call
		return require(script.App.Accordion.AccordionView)
	end)

	v.Tile = {
		SaveTile = lazify(function() -- inferred equivalent call
			return require(script.App.Tile.SaveTile.SaveTile)
		end),
		ItemTile = lazify(function() -- inferred equivalent call
			return require(script.App.Tile.ItemTile.ItemTile)
		end),
		ItemTileEnums = require(script.App.Tile.Enum.ItemTileEnums),
	}

	v.Utility = {
		SpringAnimatedItem = require(script.Utility.SpringAnimatedItem),
		OpenTypeSupport = require(script.Utility.OpenTypeSupport),
	}

	v.ModalBottomSheet = lazify(function() -- inferred equivalent call
		return require(script.ModalBottomSheet.ModalBottomSheet)
	end)

	if _G.__UIBLOX_TRACK_USAGE__ then
		local UsageTracker = require(script.Parent.UsageTracker)

		v = UsageTracker.trackMemberAccess("UIBlox", v, UsageTracker.isReactComponent)
	end

	if p.enableTraceLevelLog then
		local Logger = require(script.Logger)
		Logger:enableTraceLog()
	end

	return v
end

return (makeConfigurable(initializeLibrary, "UIBlox", UIBloxDefaultConfig))