local percentReportingNetworkProfileAfterStartup = tonumber(settings():GetFVariable("PercentReportingNetworkProfileAfterStartup"))

local NetworkProfiler = {}
NetworkProfiler.__index = NetworkProfiler

NetworkProfiler.aggregate = {
	queued = 0,
	nameLookup = 0,
	connect = 0,
	sslHandshake = 0,
	makeRequest = 0,
	receiveResponse = 0,
}

function NetworkProfiler.track(p, event)
	p.aggregate.queued = p.aggregate.queued + event.queued
	if event.nameLookup >= 0 then
		p.aggregate.nameLookup = p.aggregate.nameLookup + event.nameLookup
	end
	if event.connect >= 0 then
		p.aggregate.connect = p.aggregate.connect + event.connect
	end
	if event.sslHandshake >= 0 then
		p.aggregate.sslHandshake = p.aggregate.sslHandshake + event.sslHandshake
	end
	if event.makeRequest >= 0 then
		p.aggregate.makeRequest = p.aggregate.makeRequest + event.makeRequest
	end
	if event.receiveResponse >= 0 then
		p.aggregate.receiveResponse = p.aggregate.receiveResponse + event.receiveResponse
	end
end

function NetworkProfiler.report(p, callback)
	callback("NetworkProfileDuringStartup", "Queued", p.aggregate.queued, percentReportingNetworkProfileAfterStartup)
	callback(
		"NetworkProfileDuringStartup",
		"NameLookup",
		p.aggregate.nameLookup,
		percentReportingNetworkProfileAfterStartup
	)
	callback("NetworkProfileDuringStartup", "Connect", p.aggregate.connect, percentReportingNetworkProfileAfterStartup)
	callback(
		"NetworkProfileDuringStartup",
		"SSLHandshake",
		p.aggregate.sslHandshake,
		percentReportingNetworkProfileAfterStartup
	)
	callback(
		"NetworkProfileDuringStartup",
		"MakeRequest",
		p.aggregate.makeRequest,
		percentReportingNetworkProfileAfterStartup
	)
	callback(
		"NetworkProfileDuringStartup",
		"ReceiveResponse",
		p.aggregate.receiveResponse,
		percentReportingNetworkProfileAfterStartup
	)
end

return NetworkProfiler