local CorePackages = game:GetService("CorePackages")

local InGameMenuDependencies = require(CorePackages.Packages.InGameMenuDependencies)
local Roact = InGameMenuDependencies.Roact
local RoactRodux = InGameMenuDependencies.RoactRodux
local t = InGameMenuDependencies.t
local UIBlox = InGameMenuDependencies.UIBlox

local Package = script.Parent.Parent.Parent

local GlobalConfig = require(Package.GlobalConfig)

local Assets = require(Package.Resources.Assets)

local OpenReportDialog = require(Package.Actions.OpenReportDialog)

local ImageSetButton = UIBlox.Core.ImageSet.ImageSetButton
local Foundation = require(CorePackages.Packages.Foundation)
local FFlagCoreUiMigrateUIBloxToFoundation = require(CorePackages.Workspace.Packages.SharedFlags).FFlagCoreUiMigrateUIBloxToFoundation

local fn = if FFlagCoreUiMigrateUIBloxToFoundation
	then Foundation.UNSTABLE.withCursorMigration
	else UIBlox.App.SelectionImage.withSelectionCursorProvider

local v =
	if FFlagCoreUiMigrateUIBloxToFoundation then Foundation.Enums.CursorType else UIBlox.App.SelectionImage.CursorKind

local Image = Foundation.Image

local strictInterface = t.strictInterface({
	userId = t.optional(t.integer),
	userName = t.optional(t.string),
	LayoutOrder = t.integer,
	dispatchOpenReportDialog = t.callback,
})

local function ReportButton(props)
	if GlobalConfig.propValidation then
		assert(strictInterface(props))
	end

	return fn(function(callback)
		if FFlagCoreUiMigrateUIBloxToFoundation then
			return Roact.createElement(Image, {
				Image = Assets.Images.ReportIcon,
				Size = UDim2.new(0, 36, 0, 36),
				backgroundStyle = { Transparency = 1 },
				imageStyle = {
					Color3 = Color3.fromRGB(255, 255, 255),
					Transparency = 0,
				},
				LayoutOrder = props.LayoutOrder,
				selection = {
					Selectable = false,
					SelectionImageObject = callback(v.RoundedRectNoInset),
				},
				onActivated = function()
					props.dispatchOpenReportDialog(props.userId, props.userName)
				end,
			})
		end
		return Roact.createElement(ImageSetButton, {
			Selectable = false,
			Image = Assets.Images.ReportIcon,
			Size = UDim2.new(0, 36, 0, 36),
			ImageColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			LayoutOrder = props.LayoutOrder,
			SelectionImageObject = callback(v.RoundedRectNoInset),
			[Roact.Event.Activated] = function()
				props.dispatchOpenReportDialog(props.userId, props.userName)
			end,
		})
	end)
end

return RoactRodux.UNSTABLE_connect2(nil, function(callback)
	return {
		dispatchOpenReportDialog = function(userId, userName)
			callback(OpenReportDialog(userId, userName))
		end,
	}
end)(ReportButton)