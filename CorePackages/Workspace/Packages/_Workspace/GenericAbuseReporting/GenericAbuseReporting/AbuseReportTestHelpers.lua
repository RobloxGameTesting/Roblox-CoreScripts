local GenericAbuseReporting = script:FindFirstAncestor("GenericAbuseReporting")
local parent = GenericAbuseReporting.Parent

local React = require(parent.React)
local RoactNetworking = require(parent.RoactServiceTags).RoactNetworking
local RoactServices = require(parent.RoactServices).RoactServices

local LoaderContext = require(GenericAbuseReporting.BeduiV2.Loaders.LoaderContext)
local MockProviders = require(GenericAbuseReporting.MockProviders)

local LoaderProvider = LoaderContext.LoaderProvider

local function wrapInAbuseReportProviders(child, options)
	local options2 = options or {}
	return React.createElement(RoactServices.ServiceProvider, {
		services = {
			[RoactNetworking] = options2.networkImpl or {},
		},
	}, {
		Providers = React.createElement(MockProviders, nil, {
			LoaderCtx = React.createElement(LoaderProvider, {
				loaders = options2.loaders or {},
				open = options2.loaderOpen == nil or options2.loaderOpen,
			}, { Child = child }),
		}),
	})
end

local function makeMinimalCloseConfig()
	return {
		version = 1,
		resources = {},
		attributes = {},
		display = { closeButtonLabel = "Close" },
		nodes = {
			root = {
				type = "paragraph",
				title = "Root",
				paragraph = "Root paragraph",
				nextButtonText = "Continue",
				next = { type = "close" },
			},
		},
		translations = {},
	}
end

local function makeListParagraphConfig()
	return {
		name = "test_list_paragraph",
		version = 1,
		resources = {},
		attributes = {},
		submission = {
			endpoint = "test",
			data = {
				abuseVector = "test",
				targetIdStr = "test",
				category = "test",
				comment = "test",
				targetType = "user",
			},
		},
		display = { closeButtonLabel = "Close" },
		nodes = {
			root = {
				type = "list",
				eyebrow = "Report",
				title = "Select an option",
				items = {
					{ id = "test", label = "TestItem1" },
				},
				nextButtonText = "Continue",
				next = { type = "close" },
			},
		},
		translations = {},
	}
end

local function makeMomentCommentConfig()
	return {
		name = "moment_comment",
		version = 5,
		attributeSchema = {
			abuseVector = { type = "string", required = true },
			entryPoint = { type = "string" },
			targetId = { type = "string", required = true, source = "caller" },
			channelId = { type = "string", required = true, source = "caller" },
			reportedUserId = { type = "string", required = true, source = "caller" },
		},
		attributes = {
			abuseVector = "moment_comment",
			entryPoint = "ua",
			targetId = "storybook-comment-id",
			channelId = "storybook-channel-id",
			reportedUserId = "1234567890",
		},
		resources = {
			abuseTypes = {
				type = "listItem",
				value = {
					{
						id = "ABUSE_CATEGORY_DATING_OR_SEXUAL_CONTENT",
						label = { ["$translate"] = "Label.AbuseRomanceSex" },
					},
					{
						id = "ABUSE_CATEGORY_OFFSITE_LINKS",
						label = { ["$translate"] = "Label.AbuseOffPlatformLinks" },
					},
					{
						id = "ABUSE_CATEGORY_PERSONAL_QUESTION",
						label = { ["$translate"] = "Label.AbusePersonalInformation" },
					},
					{
						id = "ABUSE_CATEGORY_VIOLENCE_OR_TERRORISM",
						label = { ["$translate"] = "Label.AbuseViolence" },
					},
					{
						id = "ABUSE_CATEGORY_SWEARING",
						label = { ["$translate"] = "Label.AbuseSwearing" },
					},
					{
						id = "ABUSE_CATEGORY_DISCRIMINATION",
						label = { ["$translate"] = "Label.AbuseDiscrimination" },
					},
					{
						id = "ABUSE_CATEGORY_BULLYING",
						label = { ["$translate"] = "Label.AbuseBullying" },
					},
					{
						id = "ABUSE_CATEGORY_SCAMMING",
						label = { ["$translate"] = "Label.AbuseScamming" },
					},
				},
			},
		},
		display = {
			closeButtonLabel = { ["$translate"] = "Action.Close" },
			titleDisclosure = {
				tooltipTitle = { ["$translate"] = "Title.HowReportsWork" },
				tooltipText = { ["$translate"] = "Description.HowReportsWork" },
				closeButtonLabel = { ["$translate"] = "Action.Close" },
			},
		},
		nodes = {
			root = {
				type = "list",
				title = { ["$translate"] = "Title.WhatIssue" },
				items = { ["$resource"] = "abuseTypes" },
				required = true,
				storeAs = "selectedAbuseType",
				nextButtonText = { ["$translate"] = "Action.Continue" },
				errorText = { ["$translate"] = "Label.GeneralError" },
				retryButtonText = { ["$translate"] = "Action.Retry" },
				next = "summary",
			},
			summary = {
				type = "comment",
				title = { ["$translate"] = "Title.TellUsMore" },
				storeAs = "comment",
				textAreaLabel = { ["$translate"] = "Label.TellUsMoreLabel" },
				placeholder = { ["$translate"] = "Label.TellUsMorePlaceholder" },
				maxLength = 1000,
				helperText = { ["$translate"] = "Label.CharacterCountWithLimit" },
				nextButtonText = { ["$translate"] = "Action.Report" },
				next = {
					type = "submitForm",
					onSuccess = "confirmation",
					onFailure = "generalError",
				},
			},
			confirmation = {
				type = "confirmation",
				title = { ["$translate"] = "Title.ReportSent" },
				message = { ["$translate"] = "Description.ReportSent" },
				nextButtonText = { ["$translate"] = "Action.Ok" },
				next = { type = "close" },
			},
			generalError = {
				type = "paragraph",
				title = { ["$translate"] = "Title.SomethingWentWrong" },
				paragraph = { ["$translate"] = "Description.SomethingWentWrong" },
				nextButtonText = { ["$translate"] = "Action.Close" },
				next = { type = "close" },
			},
		},
		submission = {
			target = { type = "default" },
			data = {
				abuseVector = { ["$attribute"] = "abuseVector" },
				targetIdStr = { ["$attribute"] = "targetId" },
				category = { ["$store"] = "selectedAbuseType.id" },
				comment = { ["$store"] = "comment" },
				custom = {
					ENTRY_POINT = { ["$attribute"] = "entryPoint" },
					COMMUNICATION_CHANNEL_ID = { ["$attribute"] = "channelId" },
					COMMUNICATION_MESSAGE_ID = { ["$attribute"] = "targetId" },
					REPORT_TARGET_USER_ID = { ["$attribute"] = "reportedUserId" },
				},
				targetType = "asset",
			},
		},
		translations = {
			["Action.Close"] = "Close",
			["Action.Continue"] = "Continue",
			["Action.Ok"] = "OK",
			["Action.Report"] = "Report",
			["Action.Retry"] = "Retry",
			["Description.HowReportsWork"] = "We'll review your report and take appropriate action.",
			["Description.ReportSent"] = "Thanks for helping keep Roblox safe.",
			["Description.SomethingWentWrong"] = "We weren't able to submit your report. Please try again later.",
			["Label.AbuseBullying"] = "Bullying",
			["Label.AbuseDiscrimination"] = "Discrimination",
			["Label.AbuseOffPlatformLinks"] = "Outside links and trading",
			["Label.AbusePersonalInformation"] = "Sharing personal information",
			["Label.AbuseRomanceSex"] = "Romance or sex",
			["Label.AbuseScamming"] = "Scams",
			["Label.AbuseSwearing"] = "Swearing",
			["Label.AbuseViolence"] = "Extreme violence",
			["Label.CharacterCountWithLimit"] = "{count}/{limit} characters",
			["Label.GeneralError"] = "Something went wrong. Please try again later.",
			["Label.TellUsMoreLabel"] = "Additional details",
			["Label.TellUsMorePlaceholder"] = "Describe what happened",
			["Title.HowReportsWork"] = "How reports work",
			["Title.ReportSent"] = "Report sent",
			["Title.SomethingWentWrong"] = "Something went wrong",
			["Title.TellUsMore"] = "Tell us more",
			["Title.WhatIssue"] = "What was the issue?",
		},
	}
end

local function makeMalformedConfig()
	return {
		version = 1,
		resources = {},
		attributes = {},
		display = { closeButtonLabel = "Close" },
		nodes = {},
		translations = {},
	}
end

local function findEventsBySubType(p, sub_event_type: string, callback)
	local calls = {}
	for _, call in p.mock.calls do
		local entry = call[2]
		if entry and entry.sub_event_type == sub_event_type and (callback == nil or callback(entry)) then
			table.insert(calls, call)
		end
	end

	return calls
end

local function findRenderErrorEvents(p)
	return findEventsBySubType(p, "Error", function(p): boolean
		local error_message = p.error_detail and p.error_detail.error_message
		return type(error_message) == "string" and error_message:sub(1, 13) == "Render error:"
	end)
end

local function findFetchErrorEvents(p)
	return findEventsBySubType(p, "Error", function(p): boolean
		local error_message = p.error_detail and p.error_detail.error_message
		return type(error_message) == "string" and error_message:sub(1, 22) == "Failed to fetch config"
	end)
end

return {
	wrapInAbuseReportProviders = wrapInAbuseReportProviders,
	makeMinimalCloseConfig = makeMinimalCloseConfig,
	makeListParagraphConfig = makeListParagraphConfig,
	makeMomentCommentConfig = makeMomentCommentConfig,
	makeMalformedConfig = makeMalformedConfig,
	findEventsBySubType = findEventsBySubType,
	findRenderErrorEvents = findRenderErrorEvents,
	findFetchErrorEvents = findFetchErrorEvents,
}