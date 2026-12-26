local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent

local parent4 = parent3.Parent
local React = require(parent4.React)

local Constants = require(parent.Constants)

local function GetUserCFrameWorldSpace(head, vrService)
	local userCFrame = vrService:GetUserCFrame(head)
	local currentCamera = workspace.CurrentCamera

	if not currentCamera.HeadLocked then
		local vrServiceUserCFrame = vrService:GetUserCFrame(Enum.UserCFrame.Head)
		userCFrame = vrServiceUserCFrame:Inverse() * userCFrame
	end

	return currentCamera.CFrame * (CFrame.new(userCFrame.p * currentCamera.HeadScale) * (userCFrame - userCFrame.p))
end

local function usePanel3DRenderStep(data, p)
	if data.anchoring == Constants.AnchoringTypes.PanelManaged and data.connectPanelManagerFunction then
		return
	end

	local ref = React.useRef(data.offset)
	local ref2 = React.useRef(nil)
	local ref3 = React.useRef(false)

	local vrService = data.vrService

	React.useEffect(function()
		ref.current = data.offset
	end, {})

	local callback = React.useCallback(function(x)
		local currentCamera = workspace.CurrentCamera

		local finalPosition
		local cframe = currentCamera.CFrame
		local headScale = currentCamera.HeadScale
		local userCFrame

		if data.anchoring == Constants.AnchoringTypes.Head then
			userCFrame = vrService:GetUserCFrame(Enum.UserCFrame.Head)

			local userCFrameWorldSpace = GetUserCFrameWorldSpace(Enum.UserCFrame.Head, vrService)

			if ref2.current == nil then
				ref2.current = userCFrameWorldSpace
			end

			assert(ref2.current ~= nil, "lastLookCFrame should not be nil.")

			if ref2.current.LookVector:Dot(userCFrameWorldSpace.LookVector) < 0.85 then
				ref3.current = true
			elseif ref2.current.LookVector:Dot(userCFrameWorldSpace.LookVector) > 0.99 then
				ref3.current = false
			end

			if ref3.current then
				ref2.current = ref2.current:Lerp(userCFrameWorldSpace, 7.2 * x)
			end

			finalPosition = userCFrameWorldSpace.Position + ref2.current.LookVector * headScale * 2
			finalPosition = Vector3.new(finalPosition.X, userCFrameWorldSpace.Position.Y, finalPosition.Z)

			local alignedPanel = data.alignedPanel
			if alignedPanel then
				local part = alignedPanel:GetPart()

				local isVisible = part
					and alignedPanel:IsPositionLockedType()
					and (alignedPanel:IsVisible() or alignedPanel.alwaysUpdatePosition)
				if isVisible then
					finalPosition = Vector3.new(
						part.Position.X,
						userCFrameWorldSpace.Position.Y - 0.4 * headScale,
						part.Position.Z
					)
				end
			end
		elseif data.anchoring == Constants.AnchoringTypes.Wrist then
			if
				vrService:GetUserCFrameEnabled(Enum.UserCFrame.RightHand)
				and vrService.GuiInputUserCFrame == Enum.UserCFrame.LeftHand
			then
				userCFrame = vrService:GetUserCFrame(Enum.UserCFrame.RightHand)
			elseif vrService:GetUserCFrameEnabled(Enum.UserCFrame.LeftHand) then
				userCFrame = vrService:GetUserCFrame(Enum.UserCFrame.LeftHand)
			end
			if not userCFrame then
				userCFrame = vrService:GetUserCFrame(Enum.UserCFrame.Head)
			end

			local position = userCFrame.Position * headScale
			local cframe2 = cframe * CFrame.new(position)
			finalPosition = cframe2.Position
		else
			return
		end

		if data.offsetCallback then
			finalPosition = data.offsetCallback({
				finalPosition = finalPosition,
				cameraHeadScale = headScale,
			})
		end

		if data.lerp and ref.current ~= nil then
			ref.current = ref.current:Lerp(data.offset, 7.2 * x)
		else
			ref.current = data.offset
		end

		local v
		if ref.current ~= nil then
			if data.faceCamera then
				local userCFrameWorldSpace = GetUserCFrameWorldSpace(Enum.UserCFrame.Head, vrService)

				v = CFrame.new(finalPosition + ref.current.Position * headScale, userCFrameWorldSpace.Position)
			else
				local rx, ry, rz = userCFrame:ToOrientation()
				local cframe2 = CFrame.new(ref.current.Position * headScale)
				v = CFrame.new(finalPosition) * CFrame.Angles(-rx, ry, -rz) * cframe2
			end
		end

		if data.tiltCallback then
			v = data.tiltCallback({
				panelCFrame = v,
				cameraHeadScale = headScale,
			})
		end

		if p.current ~= nil then
			p.current.CFrame = v

			p.current.Size = Vector3.new(data.partSize.X * headScale, data.partSize.Y * headScale, 0.05)
		end
	end, {
		data.anchoring,
		data.faceCamera,
		data.lerp,
		data.offset,
		data.partSize,
		data.alignedPanel,
		data.offsetCallback,
		data.tiltCallback,
	})

	React.useEffect(function()
		if data.anchoring ~= Constants.AnchoringTypes.World then
			local cFrameChangedConnection
			local cFrameChangedConnection2

			local function onCurrentCameraChanged()
				if cFrameChangedConnection then
					cFrameChangedConnection:Disconnect()
				end
				if workspace.CurrentCamera then
					cFrameChangedConnection = workspace.CurrentCamera:GetPropertyChangedSignal("CFrame")
						:Connect(function()
							callback(0)
						end)
				end
			end

			local currentCameraChangedConnection = workspace:GetPropertyChangedSignal("CurrentCamera")
				:Connect(onCurrentCameraChanged)
			onCurrentCameraChanged()

			if data.alignedPanel then
				local part = data.alignedPanel:GetPart()
				if part then
					cFrameChangedConnection2 = part:GetPropertyChangedSignal("CFrame"):Connect(function()
						callback(0)
					end)
				end
			end

			local movementUpdateEventConnection = data.movementUpdateEvent:Connect(callback)

			return function()
				movementUpdateEventConnection:Disconnect()
				currentCameraChangedConnection:Disconnect()
				if cFrameChangedConnection then
					cFrameChangedConnection:Disconnect()
				end
				if cFrameChangedConnection2 then
					cFrameChangedConnection2:Disconnect()
				end
			end
		end
		return function() end
	end, { data.anchoring, callback })
end

return usePanel3DRenderStep