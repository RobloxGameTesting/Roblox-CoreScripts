local CorePackages = game:GetService("CorePackages")
local getClientReplicator = require(script.Parent.Parent.Parent.Util.getClientReplicator)

local Roact = require(CorePackages.Packages.Roact)
local RoactRodux = require(CorePackages.Packages.RoactRodux)

local Actions = script.Parent.Parent.Parent.Actions
local AppendRecentDumpPath = require(Actions.AppendRecentDumpPath)
local SetRCCProfilerState = require(Actions.SetRCCProfilerState)

local RCCProfilerDataCompleteListener = Roact.Component:extend("RCCProfilerDataCompleteListener")

function RCCProfilerDataCompleteListener:didMount()
	local clientReplicator = getClientReplicator()
	if clientReplicator then
		self.completeSignal = clientReplicator.RCCProfilerDataComplete:Connect(function(flag, message)
			if self.props.waitingForRecording then
				if flag then
					self.props.dispatchSetRCCProfilerState(false, message)
					self.props.dispatchAppendRecentDumpPath(message)
				else
					warn(message)
					self.props.dispatchSetRCCProfilerState(false)
				end
			end
		end)
	end
end

function RCCProfilerDataCompleteListener:willUnmount()
	if self.completeSignal then
		self.completeSignal:Disconnect()
		self.completeSignal = nil
	end
end

function RCCProfilerDataCompleteListener:render()
	return nil
end

local function mapStateToProps(props, _)
	return { waitingForRecording = props.MicroProfiler.waitingForRecording }
end

local function mapDispatchToProps(callback)
	return {
		dispatchAppendRecentDumpPath = function(message: string)
			callback(AppendRecentDumpPath(message))
		end,
		dispatchSetRCCProfilerState = function(a, b)
			callback(SetRCCProfilerState(a, b))
		end,
	}
end

return RoactRodux.UNSTABLE_connect2(mapStateToProps, mapDispatchToProps)(RCCProfilerDataCompleteListener)