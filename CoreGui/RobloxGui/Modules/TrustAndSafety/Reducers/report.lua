local CorePackages = game:GetService("CorePackages")

local Cryo = require(CorePackages.Packages.Cryo)
local Rodux = require(CorePackages.Packages.Rodux)

local Package = script.Parent.Parent

local OpenReportMenu = require(Package.Actions.OpenReportMenu)
local CloseReportMenu = require(Package.Actions.CloseReportMenu)
local OpenReportDialog = require(Package.Actions.OpenReportDialog)
local OpenCategoryMenu = require(Package.Actions.OpenCategoryMenu)
local SelectReportCategory = require(Package.Actions.SelectReportCategory)
local OpenReportSentDialog = require(Package.Actions.OpenReportSentDialog)
local CloseReportSentDialog = require(Package.Actions.CloseReportSentDialog)
local SelectReportListing = require(Package.Actions.SelectReportListing)
local SetVoiceReportingFlow = require(Package.Actions.SetVoiceReportingFlow)
local BeginReportFlow = require(Package.Actions.BeginReportFlow)
local EndReportFlow = require(Package.Actions.EndReportFlow)
local NavigateBack = require(Package.Actions.NavigateBack)
local Constants = require(Package.Resources.Constants)

return Rodux.createReducer({
	currentPage = Constants.Page.None,
	history = {},
	voiceReportingFlowEnabled = true,
	reportType = Constants.ReportType.Any,
	beginningReportType = Constants.ReportType.Any,
	reportCategory = Constants.Category.None,
	targetPlayer = nil,
	beginningTimestamp = 0,
	sortedUserIds = {},
}, {
	[EndReportFlow.name] = function(p, _)
		return Cryo.Dictionary.join(p, {
			history = {},
			currentPage = Constants.Page.None,
			targetPlayer = Cryo.None,
			reportType = Constants.ReportType.Any,
		})
	end,
	[BeginReportFlow.name] = function(p, p2)
		local v = {
			reportCategory = Constants.Category.None,
			beginningTimestamp = workspace:GetServerTimeNow(),
			sortedUserIds = {},
			history = { Constants.Page.None },
		}
		if p2.reportType == Constants.ReportType.Place then
			return Cryo.Dictionary.join(p, v, {
				reportType = p2.reportType,
				beginningReportType = p2.reportType,
				currentPage = Constants.Page.ReportForm,
				targetPlayer = Cryo.None,
			})
		elseif p2.reportType == Constants.ReportType.Player then
			return Cryo.Dictionary.join(p, v, {
				reportType = p2.reportType,
				beginningReportType = p2.reportType,
				targetPlayer = p2.targetPlayer,
				currentPage = if p.voiceReportingFlowEnabled then Constants.Page.Category else Constants.Page.ReportForm,
			})
		end
		return Cryo.Dictionary.join(p, v, {
			reportType = Constants.ReportType.Any,
			beginningReportType = Constants.ReportType.Any,
			targetPlayer = Cryo.None,
			currentPage = if p.voiceReportingFlowEnabled then Constants.Page.Category else Constants.Page.Listing,
		})
	end,

	[NavigateBack.name] = function(p, _)
		local currentPage = p.history[#p.history] or p.currentPage
		local history = Cryo.List.removeIndex(p.history, #p.history)

		return Cryo.Dictionary.join(p, {
			history = history,
			currentPage = currentPage,
		})
	end,
	[SelectReportCategory.name] = function(data, p)
		local isExperience = p.reportCategory == Constants.Category.Experience
		local isPlayer = data.beginningReportType == Constants.ReportType.Player

		local currentPage = Constants.Page.Listing
		local reportType = data.reportType
		local v = isExperience or isPlayer

		if v then
			currentPage = Constants.Page.ReportForm
			if isExperience then
				reportType = Constants.ReportType.Place
			end
		end

		local joined = Cryo.List.join(data.history, { data.currentPage })

		return Cryo.Dictionary.join(data, {
			history = joined,
			currentPage = currentPage,
			reportType = reportType,
			reportCategory = p.reportCategory,
		})
	end,
	[SelectReportListing.name] = function(p, data)
		local joined = Cryo.List.join(p.history, { p.currentPage })

		return Cryo.Dictionary.join(p, {
			sortedUserIds = Cryo.List.join(data.sortedUserIds or {}, {}),
			history = joined,
			currentPage = Constants.Page.ReportForm,
			reportType = data.reportType,
			targetPlayer = data.targetPlayer or Cryo.None,
		})
	end,
	[OpenReportMenu.name] = function(p, _)
		return Cryo.Dictionary.join(p, { isReportMenuOpen = true })
	end,

	[CloseReportMenu.name] = function(p, _)
		return Cryo.Dictionary.join(p, { isReportMenuOpen = false })
	end,

	[OpenReportSentDialog.name] = function(p, p2)
		return Cryo.Dictionary.join(p, {
			currentPage = Constants.Page.ReportSent,
			reportType = p2.reportType,
			targetPlayer = p2.targetPlayer or Cryo.None,
		})
	end,
	[SetVoiceReportingFlow.name] = function(p, p2)
		return Cryo.Dictionary.join(p, { voiceReportingFlowEnabled = p2.enable })
	end,
})