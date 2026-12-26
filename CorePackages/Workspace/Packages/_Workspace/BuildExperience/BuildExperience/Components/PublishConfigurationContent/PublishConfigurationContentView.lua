local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)
local useLocalization = require(parent.Localization).Hooks.useLocalization
local LocalizationStrings = require(BuildExperience.LocalizationStrings)
local FFlagBuildCheckGamePermissions = require(BuildExperience.Flags.FFlagBuildCheckGamePermissions)
local FFlagBuildExperienceSuggestedContentRating = require(BuildExperience.Flags.FFlagBuildExperienceSuggestedContentRating)

local SuggestedContentRatingCardContainer = if FFlagBuildExperienceSuggestedContentRating
	then require(BuildExperience.Components.SuggestedContentRatingCard.SuggestedContentRatingCardContainer)
	else nil

local BuildMaturityBanner = require(BuildExperience.Components.GameConfigurations.BuildMaturityBanner.BuildMaturityBanner)
local GameConfigurationList = require(BuildExperience.Components.GameConfigurations.GameConfigurationList.GameConfigurationList)

local View = Foundation.View

local IconName = Foundation.Enums.IconName

local function PublishConfigurationContentView(props)
	local testId = props.testId or "game-configuration-content"
	local localization = useLocalization({
		contentBody = if FFlagBuildExperienceSuggestedContentRating
			then LocalizationStrings.PUBLISH_SUGGESTED_RATING_CONTENT_BODY
			else LocalizationStrings.PUBLISH_CONTENT_BODY,
		contentMaturity = LocalizationStrings.PUBLISH_CONTENT_MATURITY,
		contentTitle = LocalizationStrings.PUBLISH_CONTENT_TITLE,
		gameDetails = LocalizationStrings.GAME_CONFIGURATION_GAME_DETAILS,
		gameDetailsBody = LocalizationStrings.GAME_CONFIGURATION_GAME_DETAILS_BODY,
		iconAndThumbnails = LocalizationStrings.GAME_CONFIGURATION_ICON_AND_THUMBNAILS,
		titleAndDescription = LocalizationStrings.GAME_CONFIGURATION_TITLE_AND_DESCRIPTION,
		versionInformationBody = LocalizationStrings.PUBLISH_VERSION_INFORMATION_BODY,
		versionInformationTitle = LocalizationStrings.PUBLISH_VERSION_INFORMATION_TITLE,
		versionHistory = LocalizationStrings.VERSION_HISTORY_TITLE,
		versionTitleDescription = LocalizationStrings.PUBLISH_VERSION_TITLE_DESCRIPTION,
	})
	local contentBody = localization.contentBody
	local contentMaturity = localization.contentMaturity
	local contentTitle = localization.contentTitle
	local gameDetails = localization.gameDetails
	local gameDetailsBody = localization.gameDetailsBody
	local iconAndThumbnails = localization.iconAndThumbnails
	local titleAndDescription = localization.titleAndDescription
	local versionInformationBody = localization.versionInformationBody
	local versionInformationTitle = localization.versionInformationTitle
	local versionHistory = localization.versionHistory
	local versionTitleDescription = localization.versionTitleDescription
	local isEditDisabled = FFlagBuildCheckGamePermissions and props.isEditDisabled
	local isIconAndThumbnailsDisabled = FFlagBuildCheckGamePermissions and props.isIconAndThumbnailsDisabled
	local rows = {
		{
			id = "icon-thumbnails",
			title = iconAndThumbnails,
			onActivated = props.onOpenIconAndThumbnails,
			isDisabled = isEditDisabled or isIconAndThumbnailsDisabled,
		},
		{
			id = "title-description",
			title = titleAndDescription,
			onActivated = props.onOpenTitleDescriptionPage,
			isDisabled = isEditDisabled,
		},
	}
	local rows2 = {
		{
			id = "content-rating",
			title = contentMaturity,
			description = props.contentMaturityText,
			trailingIcon = IconName.ArrowUpRightFromSquare,
			onActivated = props.onOpenContentMaturity,
			isDisabled = isEditDisabled,
		},
	}
	local rows3 = {}
	table.insert(rows3, {
		id = "version-title-description",
		title = versionTitleDescription,
		onActivated = props.onOpenVersionTitleDescriptionPage,
	})
	table.insert(rows3, {
		id = "version-history",
		title = versionHistory,
		onActivated = props.onOpenVersionHistory,
		isDisabled = isEditDisabled,
	})

	return React.createElement(View, {
		LayoutOrder = props.layoutOrder,
		tag = "col gap-large size-full-0 auto-y",
		testId = testId,
	}, {
		VersionInformation = React.createElement(GameConfigurationList, {
			layoutOrder = 1,
			title = versionInformationTitle,
			body = versionInformationBody,
			rows = rows3,
			onRowActivated = props.onRowActivated,
			testId = `{testId}-version-information`,
		}),
		GameDetails = React.createElement(GameConfigurationList, {
			layoutOrder = 2,
			title = gameDetails,
			body = gameDetailsBody,
			rows = rows,
			onRowActivated = props.onRowActivated,
			testId = `{testId}-game-details`,
		}),
		Content = React.createElement(View, {
			LayoutOrder = 3,
			tag = "col gap-medium size-full-0 auto-y",
			testId = `{testId}-content-section`,
		}, {
			Configuration = React.createElement(GameConfigurationList, {
				layoutOrder = 1,
				title = contentTitle,
				body = contentBody,
				rows = rows2,
				beforeRows = if FFlagBuildExperienceSuggestedContentRating and props.suggestedRatingUniverseId ~= nil and not isEditDisabled
					then React.createElement(SuggestedContentRatingCardContainer, {
						universeId = props.suggestedRatingUniverseId,
						layoutOrder = 2,
					})
					else nil,

				onRowActivated = props.onRowActivated,
				testId = `{testId}-content`,
			}),
			BuildMaturityBanner = if props.buildMaturityBannerText ~= nil
				then React.createElement(BuildMaturityBanner, { text = props.buildMaturityBannerText })
				else nil,
		}),
	})
end

return PublishConfigurationContentView