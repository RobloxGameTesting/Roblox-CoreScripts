local EditProfileBackgroundAnalyticsContext = require(script.EditProfileBackgroundAnalyticsContext)

return {
	Context = EditProfileBackgroundAnalyticsContext,
	EventNames = require(script.Enums.EventNames),
	ErrorTypes = require(script.Enums.ErrorTypes),
	setupFireAnalyticsEvents = require(script.setupFireAnalyticsEvents),
	useAnalytics = require(script.useAnalytics),
}