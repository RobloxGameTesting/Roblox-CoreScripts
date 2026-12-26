local CorePackages = game:GetService("CorePackages")
local VRHub = require(CorePackages.Workspace.Packages.VrCommon).VRHub
local IsVRAppBuild = require(CorePackages.Workspace.Packages.AppCommonLib).IsVRAppBuild
local React = require(CorePackages.Packages.React)

local RunService = game:GetService("RunService")
local ToolTip = require(script.Parent.ToolTip)

local LuauPolyfill = require(CorePackages.Packages.LuauPolyfill)

local dict = {}

local function onRenderStepped(_)
	if IsVRAppBuild() then
		for _, v in pairs(dict) do
			local controllerModel = VRHub:GetControllerModel(v.Button.Controller)
			local buttonPosition
			if controllerModel then
				buttonPosition = controllerModel:getButtonPosition(v.Button.ButtonKeycode)
			end

			if v.Part then
				if controllerModel == nil or buttonPosition == nil then
					v.Part.Position = Vector3.new(-99999, -99999, -99999)
				else
					v.Part.Position = buttonPosition
				end
			end
		end
	end
end

function spawnTooltipPart()
	local tooltipPart = Instance.new("Part")
	tooltipPart.Name = "TooltipPart"
	tooltipPart.Position = Vector3.new(0, -100, 0)
	tooltipPart.Anchored = true
	tooltipPart.CanCollide = false
	tooltipPart.Transparency = 1
	tooltipPart.Size = Vector3.new(0.1, 0.1, 0.1)
	tooltipPart.Parent = game.Workspace

	local billboardGui = Instance.new("BillboardGui")
	billboardGui.Parent = tooltipPart
	billboardGui.Adornee = tooltipPart
	billboardGui.AlwaysOnTop = true
	billboardGui.Active = false
	billboardGui.Size = UDim2.new(1, 0, 1, 0)

	return tooltipPart
end

function showTooltipText(p)
	for _, label in ipairs(p.Part:GetDescendants()) do
		if label:IsA("TextLabel") and label.Name == "Body" then
			label.ZIndex = 10
		end
	end
end

function Tooltips(props)
	for k, button in pairs(props.tooltipButtons) do
		dict[k] = {
			Button = button,
			Part = spawnTooltipPart(),
		}
	end

	React.useEffect(function()
		for _, v in pairs(dict) do
			showTooltipText(v)
		end
	end, {})

	RunService.RenderStepped:Connect(onRenderStepped)

	return React.createElement(
		"Frame",
		{},
		(LuauPolyfill.Array.map(dict, function(p, key)
			return (React.createElement(ToolTip, {
				controllerPart = p.Part,
				tooltipText = props.tooltipButtons[key].Text,
			}))
		end))
	)
end

return Tooltips