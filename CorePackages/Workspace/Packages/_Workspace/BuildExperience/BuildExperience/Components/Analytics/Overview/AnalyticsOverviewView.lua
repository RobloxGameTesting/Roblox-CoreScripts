local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)

local View = Foundation.View
local Text = Foundation.Text

local AnalyticsMetric = require(BuildExperience.Analytics.AnalyticsMetric)
local AnalyticsWindow = require(BuildExperience.Analytics.AnalyticsWindow)
local CreatorAnalytics = require(parent.DataHydration.CreatorAnalytics)
local FFlagBuildAnalyticsGoals = require(BuildExperience.Flags.FFlagBuildAnalyticsGoals)
local MetricDetailSheet = require(BuildExperience.Components.Analytics.MetricDetailSheet.MetricDetailSheet)
local StatsCard = require(BuildExperience.Components.Analytics.StatsCard.StatsCard)
local StatsCardContainer = require(BuildExperience.Components.Analytics.StatsCardContainer)
local GoalsSection = require(BuildExperience.Components.Analytics.Goals.GoalsSection)
local InstantStatCard = require(script.Parent.InstantStatCard)
local InstantStatsRow = require(script.Parent.InstantStatsRow)
local WindowSegmentedControl = require(script.Parent.WindowSegmentedControl)

local function sectionHeading(text: string, testId: string) -- 2 equivalent calls inferred from this helper
	return React.createElement(Text, {
		LayoutOrder = 1,
		Text = text,
		tag = "size-full-0 auto-y text-heading-small text-align-x-left content-emphasis",
		testId = testId,
	})
end

local function AnalyticsOverviewView(props)
	local testId = props.testId or "AnalyticsOverviewView"

	local overview = React.createElement(View, {
		LayoutOrder = 1,
		tag = "col gap-xlarge size-full-0 auto-y",
		testId = `{testId}.Overview`,
	}, {
		Heading = sectionHeading(props.overviewTitle, `{testId}.OverviewHeading`), -- inferred equivalent call

		InstantStats = React.createElement(InstantStatsRow, {
			layoutOrder = 2,
			stats = props.instantStats,
		}),
	})

	local keyStats = React.createElement(View, {
		LayoutOrder = 2,
		tag = "col gap-large size-full-0 auto-y",
		testId = `{testId}.KeyStats`,
	}, {
		Heading =
			if FFlagBuildAnalyticsGoals then nil else sectionHeading(props.keyStatsTitle, `{testId}.KeyStatsHeading`), -- inferred equivalent call
		WindowToggle = React.createElement(WindowSegmentedControl, {
			layoutOrder = 2,
			windows = props.windows,
			selectedWindowId = props.selectedWindowId,
			onWindowSelected = props.onWindowSelected,
		}),
		Cards = if FFlagBuildAnalyticsGoals
			then nil
			else React.createElement(StatsCardContainer, {
				layoutOrder = 3,
				cards = props.statsCards,
			}),
		Goals = if FFlagBuildAnalyticsGoals
			then React.createElement(GoalsSection, {
				onOpenChat = props.onOpenChat,
				onOpenFunnelChat = props.onOpenFunnelChat,
				universeId = props.universeId,
				window = props.window,
				layoutOrder = 4,
				testId = `{testId}.Goals`,
			})
			else nil,
	})

	local sheet = props.sheet
	return React.createElement(View, {
		LayoutOrder = props.layoutOrder,
		tag = {
			["col gap-xxlarge size-full-0 auto-y"] = true,
			["padding-bottom-xlarge"] = FFlagBuildAnalyticsGoals,
		},
		testId = testId,
	}, {
		Overview = overview,
		KeyStats = keyStats,
		Sheet = if sheet ~= nil
			then React.createElement(MetricDetailSheet, {
				metricId = sheet.metricId,
				universeId = sheet.universeId,
				window = sheet.window,
				latestAvailableTime = sheet.latestAvailableTime,
				metadataStatus = sheet.metadataStatus,
				onClose = props.onSheetClose,
				onOpenChat = props.onOpenChat,
			})
			else nil,
	})
end

return AnalyticsOverviewView