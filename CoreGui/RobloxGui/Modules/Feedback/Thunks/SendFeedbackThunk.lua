local CorePackages = game:GetService("CorePackages")
local InGameMenuDependencies = require(CorePackages.Packages.InGameMenuDependencies)
local Promise = InGameMenuDependencies.Promise
local PerformFetch = require(CorePackages.Workspace.Packages.Http).PerformFetch

local Package = script.Parent.Parent

local PostFeedback = require(Package.Network.PostFeedback)

local IncrementFeedbackSubmissionAttempts = require(Package.Actions.IncrementFeedbackSubmissionAttempts)

return function(p, p2, p3, p4, p5, p6, p7, p8)
	return PerformFetch.Single("PostFeedbackRequest", function(object)
		return PostFeedback(
			p,
			p2,
			p3,
			p4,
			p5,
			p6,
			p7
		):andThen(function(p)
			object:dispatch(IncrementFeedbackSubmissionAttempts(p8))
			return Promise.resolve(p)
		end, function(err)
			return Promise.reject(err)
		end)
	end)
end