local CorePackages = game:GetService("CorePackages")

local Roact = require(CorePackages.Packages.Roact)
local RoactRodux = require(CorePackages.Packages.RoactRodux)
local UIBlox = require(CorePackages.Packages.UIBlox)
local t = require(CorePackages.Packages.t)

local Toast = UIBlox.App.Dialog.Toast

local Images = UIBlox.App.ImageSet.Images

local withLocalization = require(CorePackages.Workspace.Packages.Localization).withLocalization

local FeedbackSubmissionToast = Roact.PureComponent:extend("FeedbackSubmissionToast")

FeedbackSubmissionToast.validateProps = t.strictInterface({
	numFeedbackSubmissionAttempts = t.optional(t.number),
})

function FeedbackSubmissionToast:render()
	if self.props.numFeedbackSubmissionAttempts == nil then
		return nil
	end

	return Roact.createElement("Frame", {
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
		ZIndex = 100,
	}, {
		Toast = withLocalization({
			toastTitle = "CoreScripts.Feedback.SubmissionToastHeader",
			toastSubtitle = "CoreScripts.Feedback.SubmissionToastBody",
		})(function(p)
			local toastTitle = p.toastTitle
			local toastSubtitle = p.toastSubtitle

			if self.props.numFeedbackSubmissionAttempts % 2 == 0 then
				toastTitle = p.toastTitle .. " "
				toastSubtitle = p.toastSubtitle .. " "
			end

			return Roact.createElement(Toast, {
				duration = 3,
				toastContent = {
					iconImage = Images["icons/status/success"],
					toastTitle = toastTitle,
					toastSubtitle = toastSubtitle,
				},
			})
		end),
	})
end

return RoactRodux.connect(function(p)
	return { numFeedbackSubmissionAttempts = p.common.numFeedbackSubmissionAttempts }
end, nil)(FeedbackSubmissionToast)