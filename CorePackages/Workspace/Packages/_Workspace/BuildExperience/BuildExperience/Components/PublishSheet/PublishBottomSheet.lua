local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)
local useLocalization = require(parent.Localization).Hooks.useLocalization
local LocalizationStrings = require(BuildExperience.LocalizationStrings)

local PublishConfigurationContentContainer = require(BuildExperience.Components.PublishConfigurationContent.PublishConfigurationContentContainer)
local PublishFooter = require(BuildExperience.Components.GameConfigurations.PublishFooter.PublishFooter)
local PublishLatestPreviewCard = require(BuildExperience.Components.GameConfigurations.PublishPreviewCard.PublishLatestPreviewCard)
local PublishPreviewCard = require(BuildExperience.Components.GameConfigurations.PublishPreviewCard.PublishPreviewCard)
local PublishStatus = require(BuildExperience.Chat.PublishStatus)
local useScrollPerformanceTracker = require(BuildExperience.Telemetry.useScrollPerformanceTracker)
local FFlagBuildCheckGamePermissions = require(BuildExperience.Flags.FFlagBuildCheckGamePermissions)
local FFlagBuildExperienceConfigurationRowTelemetry = require(BuildExperience.Flags.FFlagBuildExperienceConfigurationRowTelemetry)
local FFlagBuildPublishSheetReturnOnBack = require(BuildExperience.Flags.FFlagBuildPublishSheetReturnOnBack)

local Sheet = Foundation.Sheet
local Text = Foundation.Text
local View = Foundation.View

local function PublishPreview(props)
	local localization = useLocalization({ loading = LocalizationStrings.BUILD_MENU_LOADING })
	local loading = localization.loading
	local publishStatus = PublishStatus.usePublishStatus(props.target)
	local previewCard = if publishStatus.isPublishLatest then PublishLatestPreviewCard else PublishPreviewCard
	local target = props.target

	return React.createElement(previewCard, {
		target = {
			universeId = target.universeId,
			placeId = target.placeId,
			experienceName = target.experienceName or loading,
			creatorName = target.creatorName,
			gameIcon = target.gameIcon,
		},
		isCreatorVerified = target.isCreatorVerified,
		layoutOrder = 1,
	})
end

local function PublishSheetContent(props)
	useScrollPerformanceTracker("LuaApp_Build_PublishSheet_Scroll", props.scrollingFrameRef)

	return React.createElement(Sheet.Content, { scrollingFrameRef = props.scrollingFrameRef }, props.children)
end

local function PublishBottomSheet(props)
	local localization = useLocalization({ publish = LocalizationStrings.BUILD_MENU_PUBLISH })
	local publish = localization.publish
	local testId = props.testId or "publish-bottom-sheet"
	local ref = React.useRef(nil)

	return React.createElement(Sheet.Root, {
		isOpen = props.isOpen,
		snapPoints = { 0.75, 1 },
		defaultSnapPointIndex = 2,
		onClose = props.onClose,
		testId = testId,
	}, {
		Header = React.createElement(
			Sheet.Header,
			{ hasCloseAffordance = true },
			{
				Title = React.createElement(Text, {
					LayoutOrder = 1,
					Text = publish,
					tag = "shrink auto-xy text-heading-small text-wrap text-align-x-left content-emphasis",
				}),
			}
		),
		Content = React.createElement(PublishSheetContent, { scrollingFrameRef = ref }, {
			Body = React.createElement(
				View,
				{ tag = "col gap-large size-full-0 auto-y" },
				{
					Preview = React.createElement(PublishPreview, { target = props.target }),
					Configuration = React.createElement(PublishConfigurationContentContainer, {
						universeId = props.target.universeId,
						placeId = if FFlagBuildExperienceConfigurationRowTelemetry then props.target.placeId else nil,
						sessionId =
							if FFlagBuildExperienceConfigurationRowTelemetry then props.target.sessionId else nil,
						onOpenTitleDescriptionPage = props.onOpenTitleDescriptionPage,
						onOpenMediaSelectionPage = props.onOpenMediaSelectionPage,
						onOpenVersionTitleDescriptionPage = props.onOpenVersionTitleDescriptionPage,
						onOpenVersionHistory = props.onOpenVersionHistory,
						isNewGame = if FFlagBuildCheckGamePermissions then props.target.isNewGameTarget else nil,
						layoutOrder = 2,
					}),
				}
			),
		}),
		Actions = React.createElement(Sheet.Actions, nil, {
			Footer = React.createElement(PublishFooter, {
				target = {
					universeId = props.target.universeId,
					placeId = props.target.placeId,
					sessionId = props.target.sessionId,
					isNewGameTarget = if FFlagBuildCheckGamePermissions then props.target.isNewGameTarget else nil,
				},
				testId = testId,
				showPreviewButton = props.showPreviewButton,

				onPreview = if FFlagBuildPublishSheetReturnOnBack then nil else props.onClose,
			}),
		}),
	})
end

return PublishBottomSheet