// define constants that on old verison of GM didn't exist
#macro fa_none 0
#macro sprite_add_ext_error_unknown -1
#macro sprite_add_ext_error_cancelled -2
#macro sprite_add_ext_error_spritenotfound -3
#macro sprite_add_ext_error_loadfailed -4
#macro sprite_add_ext_error_decompressfailed -5
#macro sprite_add_ext_error_setupfailed -6

#macro GM_is_sandboxed IS_SANDBOXXED
#macro _RICCYLOADER_OBJ_GMLIVE asset_get_index(RICCYLOADER_OBJ_GMLIVE_NAME)

#macro _RICCYLOADER_VERSION "1.0.0" // external version aka say changes to UI location etc
#macro _RICCYLOADER_ENGINE_VERSION "1.0" // internal actual engine version aka say changes to mod.json

//#macro trace repeat (__trace_1(_GMFILE_, ":" + string(_GMLINE_) + ":")) __trace

try{trace("hi")
}catch(e){
function trace() {
    var _msg = "";
    for (var _argi = 0; _argi < argument_count; _argi++) {
        _msg += " " + string(argument[_argi]);
    }
    show_debug_message(_msg);
}
}


enum mod_states{
	choosing = 0,
	running = 1,
}
enum mod_execution_events{
	init_event = -1,
	create_event = 0,
	step_event = 1,
	draw_event = 2,
	draw_gui_event = 3,
	cleanup_event = 4,
}

enum hook_registering_states{
	create_hook = 0,
	delete_hook = 1,
	//add_asset = 2,
}

enum runners{
	gmlive = 0,
	catspeak = 1,
}

globalvar IS_SANDBOXXED;
trace("RiccyLoader is starting up!");

function mod_constructor(_version, _init = noone, _create=noone, _step=noone, _draw = noone, _draw_gui = noone, _cleanup=noone, _alarms = [], _name = "Unknown", _desc="Unknown", _author="Unknown", _mod_version="1.0.0", _internal=false, _runtime = "gmlive", _path_to_mod="") constructor{
	create = _create
	step = _step
	cleanup = _cleanup
	version = _version
	name = _name
	
	if _name == noone
		name = "Unknown"
		
	desc = _desc
	if _desc == noone
		desc = "Unknown"
	
	auth = _author
	if _author == noone
		auth = "Unknown"

	mod_version = _mod_version
	if _mod_version == noone
		mod_version = "1.0.0"

	draw = _draw
	draw_gui = _draw_gui
	internal = _internal
	sprites_to_free = []
	surfaces_to_free = []
	buffers_to_free = []
	audio_to_free = []
	ds_to_free = []

	mod_globals = {};
	init = _init
	alarms_functions = []
	array_copy(alarms_functions, 0, _alarms, 0, array_length(_alarms))
	alarms = array_create(array_length(alarms_functions), -1)
	
	global_array = [];
	
	runtime = _runtime
	enabled = false
	path_to_mod = _path_to_mod
}

#region polyfills
trace("RiccyLoader: Loading polyfills...");
var s = {"s":1}
try{
	struct_exists(s, "s");
}catch(e){
	function struct_exists(struct, name){
		return variable_struct_exists(struct, name)
	}
	
}

try{
	struct_get(s, "s");
}catch(e){
	function struct_get(struct, name){
		return variable_struct_get(struct, name)
	}
	
}

try{
	struct_set(s, "a", 1);
}catch(e){
	function struct_set(struct, name, val){
		variable_struct_set(struct, name, val);
	}
	
}

try{
	struct_get_names(s)
}catch(e){
	function struct_get_names(struct){
		return variable_struct_get_names(struct)
	}
	
}

try{
	struct_names_count(s)
}catch(e){
	function struct_names_count(struct_id){
		return variable_struct_names_count(struct_id)
	}

}

var s = []
try{
	array_contains(s, 1);
}catch(e){
	function array_contains(array, value, offset=0, length=undefined){
		if offset < 0
			offset = max(0, array_length(array) + offset);

		var t = 0
		if length == undefined
			length = array_length(array) - offset
		
		if length > 0{
			for (var i = offset; i < array_length(array); i++){
				t++;
				if t > length
					break
				if array[i] == value
					return true
			}
		} else{
			length = abs(length)
			for (var i = offset; i >= 0; i--){
				t++;
				if t > length
					break
				if array[i] == value
					return true
			}
		}
		
		return false
	}
}


try{
	array_get_index(s, 1);
}catch(e){
	function array_get_index(array, value, offset=0, length=undefined){
		if offset < 0
			offset = max(0, array_length(array) + offset);

		var t = 0
		if length == undefined
			length = array_length(array) - offset
		
		if length > 0{
			for (var i = offset; i < array_length(array); i++){
				t++;
				if t > length
					break
				if array[i] == value
					return i
			}
		} else{
			length = abs(length)
			for (var i = offset; i >= 0; i--){
				t++;
				if t > length
					break
				if array[i] == value
					return i
			}
		}
		
		return -1
	}
}

try{
	array_any([], function(a, b){return true});
}catch(e){
	function array_any(array, func, offset=0, length=undefined){
		if offset < 0
			offset = max(0, array_length(array) + offset);

		var t = 0
		if length == undefined
			length = array_length(array) - offset
		
		if length > 0{
			for (var i = offset; i < array_length(array); i++){
				t++;
				if t > length
					break
				if func(array[i], i)
					return true
			}
		} else{
			length = abs(length)
			for (var i = offset; i >= 0; i--){
				t++;
				if t > length
					break
				if func(array[i], i)
					return true
			}
		}
		
		return false
	}
}

try{
	array_contains_ext(s, [1]);
}catch(e){
	function array_contains_ext(array, values, matchall=false, offset=0, length=undefined){
		if offset < 0
			offset = max(0, array_length(array) + offset);

		var t = 0
		if length == undefined
			length = array_length(array) - offset
		
		var didfound = false;
		if length > 0{
			for (var j = 0; j < array_length(values); j++){
				t = 0
				for (var i = offset; i < array_length(array); i++){
					t++;
					if t > length
						break
					if array[i] == values[j]{
						if !matchall
							return true
						didfound = true;
						break
					}
				}
				if !didfound && matchall
					return false
				didfound = false;
			}
		} else{
			length = abs(length)
			for (var j = 0; j < array_length(values); j++){
				t = 0
				for (var i = offset; i >= 0; i--){
					t++;
					if t > length
						break
					if array[i] == values[j]{
						if !matchall
							return true
						didfound = true
						break
					}
				}
				if !didfound && matchall
					return false
				didfound = false;
			}
		}
				
		return matchall
	}
}

try{
	array_concat([], [])
}catch(e){
	function array_concat(){
		var s = []
		for (var i = 0; i < argument_count; i++){
			var arr = argument[i];
			if is_array(arr){
				for (var j = 0; j < array_length(arr); j++){
					array_push(s, arr[j])
				}
			}
		}
		return s
	}
}

var s = [1]
try{
	array_first(s)
}catch(e){
	function array_first(arr){
		if array_length(arr) == 0 return undefined
		return arr[0];
	}
}

try{
	array_last(s)
}catch(e){
	function array_last(arr){
		if array_length(arr) == 0 return undefined
		return arr[array_length(arr)-1];
	}
}

try{
	struct_remove(s, "s")
}catch(e){
	function struct_remove(struct, name){
		variable_struct_remove(struct, name)
	}
	
}

#region GM_is_sandboxed
#macro IS_WINDOWS os_type == os_windows

if IS_WINDOWS{
	// pretty hacky check
	// so the reason why we check all files in system32 is because:
	// - Why would somebody go to the extent of erasing almost every single system file just for this check to fail?
	// - Most importantly *how*
	// So with that estabilished we check every single one, maybe some people don't have specific pngs, but almost all installs
	// are gonna have say cmd.exe, sethc.exe, plus a couple of important DLLs
	// but what if you could get rid of them? as cmd.exe isn't critical, nor sethc.exe, and i mean it takes maybe a second or
	// two, as the check runs only once at startup and still it's pretty cheap
	// anyway that aside gamemaker tells you "nah mate it ain't exist" if you disable the sandbox
	// as a sandboxxed runtime ONLY allows you to write & read from and to game storage (e.g. %appdata%/your_game_name)
	// if it instead tells you "yeah mate it exists" then it HAS to be disabled
	// again somebody could write a hook, and just tell it "yeah mate it exists" even if it doesn't
	// ......but geninuely, *why*, why would you?
	// now in theory it's possible to reroute the windows installation to another drive, but again *why* would you?????
	// what are you achieving???? it's going to fuck up everything anyway so!
	// EDIT: I actually decided to go in there mate and delete some of them mate simply because
	// ... yknow??? also with string and windir it was gonna take much longer soooo
	
	var windir = environment_get_variable("windir");
	var file_paths_to_check = [string("{0}/System32/MosStorage.dll,", windir),
							   string("{0}/System32/mpeval.dll,", windir),
							   string("{0}/System32/mpr.dll,", windir),
							   string("{0}/System32/mprapi.dll,", windir),
							   string("{0}/System32/mprddm.dll,", windir),
							   string("{0}/System32/mprdim.dll,", windir),
							   string("{0}/System32/mprext.dll,", windir),
							   string("{0}/System32/mprmsg.dll,", windir),
							   string("{0}/System32/MPSSVC.dll,", windir),
							   string("{0}/System32/mpunits.dll,", windir),
							   string("{0}/System32/MrmCoreR.dll,", windir),
							   string("{0}/System32/MrmDeploy.dll,", windir),
							   string("{0}/System32/MrmIndexer.dll,", windir),
							   string("{0}/System32/mrt100.dll,", windir),
							   string("{0}/System32/mrt_map.dll,", windir),
							   string("{0}/System32/ms3dthumbnailprovider.dll,", windir),
							   string("{0}/System32/msaatext.dll,", windir),
							   string("{0}/System32/msacm32.dll,", windir),
							   string("{0}/System32/msafd.dll,", windir),
							   string("{0}/System32/MSAJApi.dll,", windir),
							   string("{0}/System32/MSAlacDecoder.dll,", windir),
							   string("{0}/System32/MSAlacEncoder.dll,", windir),
							   string("{0}/System32/MSAMRNBDecoder.dll,", windir),
							   string("{0}/System32/MSAMRNBEncoder.dll,", windir),
							   string("{0}/System32/MSAMRNBSink.dll,", windir),
							   string("{0}/System32/MSAMRNBSource.dll,", windir),
							   string("{0}/System32/MSAProfileNotificationHandler.dll,", windir),
							   string("{0}/System32/msasn1.dll,", windir),
							   string("{0}/System32/MSAudDecMFT.dll,", windir),
							   string("{0}/System32/msaudite.dll,", windir),
							   string("{0}/System32/msauserext.dll,", windir),
							   string("{0}/System32/mscat32.dll,", windir),
							   string("{0}/System32/msclmd.dll,", windir),
							   string("{0}/System32/mscms.dll,", windir),
							   string("{0}/System32/mscoree.dll,", windir),
							   string("{0}/System32/mscorier.dll,", windir),
							   string("{0}/System32/mscories.dll,", windir),
							   string("{0}/System32/msctf.dll,", windir),
							   string("{0}/System32/MsCtfMonitor.dll,", windir),
							   string("{0}/System32/msctfp.dll,", windir),
							   string("{0}/System32/msdadiag.dll,", windir),
							   string("{0}/System32/msdart.dll,", windir),
							   string("{0}/System32/msdelta.dll,", windir),
							   string("{0}/System32/msdmo.dll,", windir),
							   string("{0}/System32/msdrm.dll,", windir),
							   string("{0}/System32/msdtckrm.dll,", windir),
							   string("{0}/System32/msdtclog.dll,", windir),
							   string("{0}/System32/msdtcprx.dll,", windir),
							   string("{0}/System32/msdtcspoffln.dll,", windir),
							   string("{0}/System32/msdtctm.dll,", windir),
							   string("{0}/System32/msdtcVSp1res.dll,", windir),
							   string("{0}/System32/msfeeds.dll,", windir),
							   string("{0}/System32/msfeedsbs.dll,", windir),
							   string("{0}/System32/MSFlacDecoder.dll,", windir),
							   string("{0}/System32/MSFlacEncoder.dll,", windir),
							   string("{0}/System32/msftedit.dll,", windir),
							   string("{0}/System32/MsftOemDllIgneous.dll,", windir),
							   string("{0}/System32/MSHEIF.dll,", windir),
							   string("{0}/System32/mshtml.dll,", windir),
							   string("{0}/System32/MshtmlDac.dll,", windir),
							   string("{0}/System32/mshtmled.dll,", windir),
							   string("{0}/System32/mshtmler.dll,", windir),
							   string("{0}/System32/msi.dll,", windir),
							   string("{0}/System32/MsiCofire.dll,", windir),
							   string("{0}/System32/ncbservice.dll,", windir),
							   string("{0}/System32/NcdAutoSetup.dll,", windir),
							   string("{0}/System32/NcdProp.dll,", windir),
							   string("{0}/System32/nci.dll,", windir),
							   string("{0}/System32/ncobjapi.dll,", windir),
							   string("{0}/System32/ncrypt.dll,", windir),
							   string("{0}/System32/ncryptprov.dll,", windir),
							   string("{0}/System32/ncryptsslp.dll,", windir),
							   string("{0}/System32/ncsi.dll,", windir),
							   string("{0}/System32/ncuprov.dll,", windir),
							   string("{0}/System32/nddeapi.dll,", windir),
							   string("{0}/System32/ndfapi.dll,", windir),
							   string("{0}/System32/ndfetw.dll,", windir),
							   string("{0}/System32/ndfhcdiscovery.dll,", windir),
							   string("{0}/System32/ndishc.dll,", windir),
							   string("{0}/System32/ndproxystub.dll,", windir),
							   string("{0}/System32/nduprov.dll,", windir),
							   string("{0}/System32/negoexts.dll,", windir),
							   string("{0}/System32/netapi32.dll,", windir),
							   string("{0}/System32/netbios.dll,", windir),
							   string("{0}/System32/NetCellcoreCellManagerProviderResources.dll,", windir),
							   string("{0}/System32/netcenter.dll,", windir),
							   string("{0}/System32/netcfgx.dll,", windir),
							   string("{0}/System32/netcorehc.dll,", windir),
							   string("{0}/System32/netdiagfx.dll,", windir),
							   string("{0}/System32/NetDriverInstall.dll,", windir),
							   string("{0}/System32/netevent.dll,", windir),
							   string("{0}/System32/netfxperf.dll,", windir),
							   string("{0}/System32/neth.dll,", windir),
							   string("{0}/System32/netid.dll,", windir),
							   string("{0}/System32/netiohlp.dll,", windir),
							   string("{0}/System32/netjoin.dll,", windir),
							   string("{0}/System32/netlogon.dll,", windir),
							   string("{0}/System32/netman.dll,", windir),
							   string("{0}/System32/NetMgmtIF.dll,", windir),
							   string("{0}/System32/netmsg.dll,", windir),
							   string("{0}/System32/netplwiz.dll,", windir),
							   string("{0}/System32/netprofm.dll,", windir),
							   string("{0}/System32/netprofmsvc.dll,", windir),
							   string("{0}/System32/netprovfw.dll,", windir),
							   string("{0}/System32/netprovisionsp.dll,", windir),
							   string("{0}/System32/NetSetupApi.dll,", windir),
							   string("{0}/System32/NetSetupEngine.dll,", windir),
							   string("{0}/System32/NetSetupShim.dll,", windir),
							   string("{0}/System32/NetSetupSvc.dll,", windir),
							   string("{0}/System32/netshell.dll,", windir),
							   string("{0}/System32/nettrace.dll,", windir),
							   string("{0}/System32/nettraceex.dll,", windir),
							   string("{0}/System32/netutils.dll,", windir),
							   string("{0}/System32/NetworkBindingEngineMigPlugin.dll,", windir),
							   string("{0}/System32/NetworkCollectionAgent.dll,", windir),
							   string("{0}/System32/NetworkDesktopSettings.dll,", windir),
							   string("{0}/System32/networkexplorer.dll,", windir),
							   string("{0}/System32/networkhelper.dll,", windir),
							   string("{0}/System32/NetworkIcon.dll,", windir),
							   string("{0}/System32/networkitemfactory.dll,", windir),
							   string("{0}/System32/NetworkMobileSettings.dll,", windir),
							   string("{0}/System32/NetworkProxyCsp.dll,", windir),
							   string("{0}/System32/NetworkQoSPolicyCSP.dll,", windir),
							   string("{0}/System32/NetworkStatus.dll,", windir),
							   string("{0}/System32/NetworkUXBroker.dll,", windir),
							   string("{0}/System32/newdev.dll,", windir),
							   string("{0}/System32/NFCProvisioningPlugin.dll,", windir),
							   string("{0}/System32/NfcRadioMedia.dll,", windir),
							   string("{0}/System32/ngccredprov.dll,", windir),
							   string("{0}/System32/NgcCtnr.dll,", windir),
							   string("{0}/System32/NgcCtnrGidsHandler.dll,", windir),
							   string("{0}/System32/NgcCtnrSvc.dll,", windir),
							   string("{0}/System32/NgcIsoCtnr.dll,", windir),
							   string("{0}/System32/ngckeyenum.dll,", windir),
							   string("{0}/System32/ngcksp.dll,", windir),
							   string("{0}/System32/ngclocal.dll,", windir),
							   string("{0}/System32/ngcpopkeysrv.dll,", windir),
							   string("{0}/System32/NgcProCsp.dll,", windir),
							   string("{0}/System32/ngcrecovery.dll,", windir),
							   string("{0}/System32/ngcsvc.dll,", windir),
							   string("{0}/System32/ngctasks.dll,", windir),
							   string("{0}/System32/NhNotifSys.dll,", windir),
							   string("{0}/System32/ninput.dll,", windir),
							   string("{0}/System32/nlaapi.dll,", windir),
							   string("{0}/System32/nlahc.dll,", windir),
							   string("{0}/System32/nlasvc.dll,", windir),
							   string("{0}/System32/nlhtml.dll,", windir),
							   string("{0}/System32/nlmgp.dll,", windir),
							   string("{0}/System32/nlmproxy.dll,", windir),
							   string("{0}/System32/nlmsprep.dll,", windir),
							   string("{0}/System32/nlsbres.dll,", windir),
							   string("{0}/System32/NlsData0000.dll,", windir),
							   string("{0}/System32/NlsData0009.dll,", windir),
							   string("{0}/System32/Nlsdl.dll,", windir),
							   string("{0}/System32/NlsLexicons0009.dll,", windir),
							   string("{0}/System32/NmaDirect.dll,", windir),
							   string("{0}/System32/normaliz.dll,", windir),
							   string("{0}/System32/NotificationController.dll,", windir),
							   string("{0}/System32/NotificationControllerPS.dll,", windir),
							   string("{0}/System32/notificationplatformcomponent.dll,", windir),
							   string("{0}/System32/npmproxy.dll,", windir),
							   string("{0}/System32/NPSM.dll,", windir),
							   string("{0}/System32/NPSMDesktopProvider.dll,", windir),
							   string("{0}/System32/nrpsrv.dll,", windir),
							   string("{0}/System32/nshhttp.dll,", windir),
							   string("{0}/System32/nshipsec.dll,", windir),
							   string("{0}/System32/nshwfp.dll,", windir),
							   string("{0}/System32/nsi.dll,", windir),
							   string("{0}/System32/nsisvc.dll,", windir),
							   string("{0}/System32/ntasn1.dll,", windir),
							   string("{0}/System32/ntdll.dll,", windir),
							   string("{0}/System32/ntdsapi.dll,", windir),
							   string("{0}/System32/ntfrsapi.dll,", windir),
							   string("{0}/System32/ntlanman.dll,", windir),
							   string("{0}/System32/NtlmShared.dll,", windir),
							   string("{0}/System32/ntmarta.dll,", windir),
							   string("{0}/System32/ntprint.dll,", windir),
							   string("{0}/System32/ntvdm64.dll,", windir),
							   string("{0}/System32/NvAgent.dll,", windir),
							   string("{0}/System32/objsel.dll,", windir),
							   string("{0}/System32/occache.dll,", windir),
							   string("{0}/System32/OcpUpdateAgent.dll,", windir),
							   string("{0}/System32/ocsetapi.dll,", windir),
							   string("{0}/System32/odbc32.dll,", windir),
							   string("{0}/System32/odbcbcp.dll,", windir),
							   string("{0}/System32/odbcconf.dll,", windir),
							   string("{0}/System32/odbccp32.dll,", windir),
							   string("{0}/System32/odbccr32.dll,", windir),
							   string("{0}/System32/odbccu32.dll,", windir),
							   string("{0}/System32/odbcint.dll,", windir),
							   string("{0}/System32/odbctrac.dll,", windir),
							   string("{0}/System32/OEMDefaultAssociations.dll,", windir),
							   string("{0}/System32/oemlicense.dll,", windir),
							   string("{0}/System32/offfilt.dll,", windir),
							   string("{0}/System32/officecsp.dll,", windir),
							   string("{0}/System32/offlinelsa.dll,", windir),
							   string("{0}/System32/offlinesam.dll,", windir),
							   string("{0}/System32/offreg.dll,", windir),
							   string("{0}/System32/ole32.dll,", windir),
							   string("{0}/System32/oleacc.dll,", windir),
							   string("{0}/System32/oleacchooks.dll,", windir),
							   string("{0}/System32/oleaccrc.dll,", windir),
							   string("{0}/System32/oleaut32.dll,", windir),
							   string("{0}/System32/oledlg.dll,", windir),
							   string("{0}/System32/oleprn.dll,", windir),
							   string("{0}/System32/OmaDmAgent.dll,", windir),
							   string("{0}/System32/omadmapi.dll,", windir),
							   string("{0}/System32/OnDemandBrokerClient.dll,", windir),
							   string("{0}/System32/OnDemandConnRouteHelper.dll,", windir),
							   string("{0}/System32/OneBackupHandler.dll,", windir),
							   string("{0}/System32/OneCoreCommonProxyStub.dll,", windir),
							   string("{0}/System32/OneCoreUAPCommonProxyStub.dll,", windir),
							   string("{0}/System32/OneDriveSettingSyncProvider.dll,", windir),
							   string("{0}/System32/OneSettingsClient.dll,", windir),
							   string("{0}/System32/onex.dll,", windir),
							   string("{0}/System32/onnxruntime.dll,", windir),
							   string("{0}/System32/OpcServices.dll,", windir),
							   string("{0}/System32/OpenCL.dll,", windir),
							   string("{0}/System32/opengl32.dll,", windir),
							   string("{0}/System32/ortcengine.dll,", windir),
							   string("{0}/System32/osbaseln.dll,", windir),
							   string("{0}/System32/OskSupport.dll,", windir),
							   string("{0}/System32/osuninst.dll,", windir),
							   string("{0}/System32/P2P.dll,", windir),
							   string("{0}/System32/P2PGraph.dll,", windir),
							   string("{0}/System32/p2pnetsh.dll,", windir),
							   string("{0}/System32/p2psvc.dll,", windir),
							   string("{0}/System32/p9np.dll,", windir),
							   string("{0}/System32/packager.dll,", windir),
							   string("{0}/System32/PackageStateChangeHandler.dll,", windir),
							   string("{0}/System32/PackageStateRoaming.dll,", windir),
							   string("{0}/System32/panmap.dll,", windir),
							   string("{0}/System32/PasswordEnrollmentManager.dll,", windir),
							   string("{0}/System32/pautoenr.dll,", windir),
							   string("{0}/System32/PayloadRestrictions.dll,", windir),
							   string("{0}/System32/PaymentMediatorServiceProxy.dll,", windir),
							   string("{0}/System32/pcacli.dll,", windir),
							   string("{0}/System32/pcadm.dll,", windir),
							   string("{0}/System32/pcaevts.dll,", windir),
							   string("{0}/System32/pcasvc.dll,", windir),
							   string("{0}/System32/PCPKsp.dll,", windir),
							   string("{0}/System32/pcrpf.dll,", windir),
							   string("{0}/System32/PCShellCommonProxyStub.dll,", windir),
							   string("{0}/System32/pcsvDevice.dll,", windir),
							   string("{0}/System32/pcwum.dll,", windir),
							   string("{0}/System32/pcwutl.dll,", windir),
							   string("{0}/System32/pdh.dll,", windir),
							   string("{0}/System32/PeerDist.dll,", windir),
							   string("{0}/System32/PeerDistAD.dll,", windir),
							   string("{0}/System32/PeerDistCacheProvider.dll,", windir),
							   string("{0}/System32/PeerDistCleaner.dll,", windir),
							   string("{0}/System32/PeerDistHttpTrans.dll,", windir),
							   string("{0}/System32/PeerDistSh.dll,", windir),
							   string("{0}/System32/PeerDistSvc.dll,", windir),
							   string("{0}/System32/PeerDistWSDDiscoProv.dll,", windir),
							   string("{0}/System32/PeopleAPIs.dll,", windir),
							   string("{0}/System32/PeopleBand.dll,", windir),
							   string("{0}/System32/PerceptionDevice.dll,", windir),
							   string("{0}/System32/PerceptionSimulation.ProxyStubs.dll,", windir),
							   string("{0}/System32/PerceptionSimulationExtensions.dll,", windir),
							   string("{0}/System32/PerceptionSimulationManager.dll,", windir),
							   string("{0}/System32/perfctrs.dll,", windir),
							   string("{0}/System32/perfdisk.dll,", windir),
							   string("{0}/System32/perfnet.dll,", windir),
							   string("{0}/System32/perfos.dll,", windir),
							   string("{0}/System32/perfproc.dll,", windir),
							   string("{0}/System32/scansetting.dll,", windir),
							   string("{0}/System32/UpdateAgent.dll,", windir),
							   string("{0}/System32/updatecsp.dll,", windir),
							   string("{0}/System32/UpdateDeploymentProvider.dll,", windir),
							   string("{0}/System32/updatepolicy.dll,", windir),
							   string("{0}/System32/upnp.dll,", windir),
							   string("{0}/System32/upnphost.dll,", windir),
							   string("{0}/System32/UPPrinterInstallsCSP.dll,", windir),
							   string("{0}/System32/upshared.dll,", windir),
							   string("{0}/System32/uReFS.dll,", windir),
							   string("{0}/System32/uReFSv1.dll,", windir),
							   string("{0}/System32/ureg.dll,", windir),
							   string("{0}/System32/url.dll,", windir),
							   string("{0}/System32/urlmon.dll,", windir),
							   string("{0}/System32/UsbCApi.dll,", windir),
							   string("{0}/System32/usbceip.dll,", windir),
							   string("{0}/System32/usbmon.dll,", windir),
							   string("{0}/System32/usbperf.dll,", windir),
							   string("{0}/System32/UsbPmApi.dll,", windir),
							   string("{0}/System32/UsbSettingsHandlers.dll,", windir),
							   string("{0}/System32/UsbTask.dll,", windir),
							   string("{0}/System32/user32.dll,", windir),
							   string("{0}/System32/UserAccountControlSettings.dll,", windir),
							   string("{0}/System32/useractivitybroker.dll,", windir),
							   string("{0}/System32/usercpl.dll,", windir),
							   string("{0}/System32/UserDataAccessRes.dll,", windir),
							   string("{0}/System32/UserDataAccountApis.dll,", windir),
							   string("{0}/System32/UserDataLanguageUtil.dll,", windir),
							   string("{0}/System32/UserDataPlatformHelperUtil.dll,", windir),
							   string("{0}/System32/UserDataService.dll,", windir),
							   string("{0}/System32/UserDataTimeUtil.dll,", windir),
							   string("{0}/System32/UserDataTypeHelperUtil.dll,", windir),
							   string("{0}/System32/UserDeviceRegistration.dll,", windir),
							   string("{0}/System32/UserDeviceRegistration.Ngc.dll,", windir),
							   string("{0}/System32/userenv.dll,", windir),
							   string("{0}/System32/userinitext.dll,", windir),
							   string("{0}/System32/UserLanguageProfileCallback.dll,", windir),
							   string("{0}/System32/usermgr.dll,", windir),
							   string("{0}/System32/usermgrcli.dll,", windir),
							   string("{0}/System32/UserMgrProxy.dll,", windir),
							   string("{0}/System32/usoapi.dll,", windir),
							   string("{0}/System32/usocoreps.dll,", windir),
							   string("{0}/System32/usosvc.dll,", windir),
							   string("{0}/System32/usp10.dll,", windir),
							   string("{0}/System32/ustprov.dll,", windir),
							   string("{0}/System32/utcutil.dll,", windir),
							   string("{0}/System32/utildll.dll,", windir),
							   string("{0}/System32/uudf.dll,", windir),
							   string("{0}/System32/UvcModel.dll,", windir),
							   string("{0}/System32/uwfcfgmgmt.dll,", windir),
							   string("{0}/System32/uwfcsp.dll,", windir),
							   string("{0}/System32/uwfservicingapi.dll,", windir),
							   string("{0}/System32/UXInit.dll,", windir),
							   string("{0}/System32/uxlib.dll,", windir),
							   string("{0}/System32/uxlibres.dll,", windir),
							   string("{0}/System32/uxtheme.dll,", windir),
							   string("{0}/System32/vac.dll,", windir),
							   string("{0}/System32/VAN.dll,", windir),
							   string("{0}/System32/Vault.dll,", windir),
							   string("{0}/System32/VaultCDS.dll,", windir),
							   string("{0}/System32/vaultcli.dll,", windir),
							   string("{0}/System32/VaultRoaming.dll,", windir),
							   string("{0}/System32/vaultsvc.dll,", windir),
							   string("{0}/System32/vbsapi.dll,", windir),
							   string("{0}/System32/vbscript.dll,", windir),
							   string("{0}/System32/vbssysprep.dll,", windir),
							   string("{0}/System32/vcamp110.dll,", windir),
							   string("{0}/System32/vcamp120.dll,", windir),
							   string("{0}/System32/vcamp140.dll,", windir),
							   string("{0}/System32/vcamp140d.dll,", windir),
							   string("{0}/System32/VCardParser.dll,", windir),
							   string("{0}/System32/vccorlib110.dll,", windir),
							   string("{0}/System32/vccorlib120.dll,", windir),
							   string("{0}/System32/vccorlib140.dll,", windir),
							   string("{0}/System32/vccorlib140d.dll,", windir),
							   string("{0}/System32/vcomp100.dll,", windir),
							   string("{0}/System32/vcomp110.dll,", windir),
							   string("{0}/System32/vcomp120.dll,", windir),
							   string("{0}/System32/vcomp140.dll,", windir),
							   string("{0}/System32/vcomp140d.dll,", windir),
							   string("{0}/System32/vcruntime140.dll,", windir),
							   string("{0}/System32/vcruntime140d.dll,", windir),
							   string("{0}/System32/vcruntime140_1.dll,", windir),
							   string("{0}/System32/vcruntime140_1d.dll,", windir),
							   string("{0}/System32/vcruntime140_1_clr0400.dll,", windir),
							   string("{0}/System32/vcruntime140_clr0400.dll,", windir),
							   string("{0}/System32/vcruntime140_threads.dll,", windir),
							   string("{0}/System32/vcruntime140_threadsd.dll,", windir),
							   string("{0}/System32/vdsbas.dll,", windir),
							   string("{0}/System32/vdsdyn.dll,", windir),
							   string("{0}/System32/vdsutil.dll,", windir),
							   string("{0}/System32/vdsvd.dll,", windir),
							   string("{0}/System32/vds_ps.dll,", windir),
							   string("{0}/System32/verifier.dll,", windir),
							   string("{0}/System32/version.dll,", windir),
							   string("{0}/System32/vertdll.dll,", windir),
							   string("{0}/System32/vfbasics.dll,", windir),
							   string("{0}/System32/vfcompat.dll,", windir),
							   string("{0}/System32/vfcuzz.dll,", windir),
							   string("{0}/System32/vfluapriv.dll,", windir),
							   string("{0}/System32/vfnet.dll,", windir),
							   string("{0}/System32/vfntlmless.dll,", windir),
							   string("{0}/System32/vfnws.dll,", windir),
							   string("{0}/System32/vfpapi.dll,", windir),
							   string("{0}/System32/vfprint.dll,", windir),
							   string("{0}/System32/vfprintpthelper.dll,", windir),
							   string("{0}/System32/vfrdvcompat.dll,", windir),
							   string("{0}/System32/vfuprov.dll,", windir),
							   string("{0}/System32/vfwwdm32.dll,", windir),
							   string("{0}/System32/VhfUm.dll,", windir),
							   string("{0}/System32/vid.dll,", windir),
							   string("{0}/System32/VideoHandlers.dll,", windir),
							   string("{0}/System32/virtdisk.dll,", windir),
							   string("{0}/System32/VmApplicationHealthMonitorProxy.dll,", windir),
							   string("{0}/System32/vmbuspipe.dll,", windir),
							   string("{0}/System32/vmbuspiper.dll,", windir),
							   string("{0}/System32/vmbusvdev.dll,", windir),
							   string("{0}/System32/vmchipset.dll,", windir),
							   string("{0}/System32/vmcompute.dll,", windir),
							   string("{0}/System32/vmcomputeeventlog.dll,", windir),
							   string("{0}/System32/VmComputeProxy.dll,", windir),
							   string("{0}/System32/VmCrashDump.dll,", windir),
							   string("{0}/System32/vmdevicehost.dll,", windir),
							   string("{0}/System32/vmdynmem.dll,", windir),
							   string("{0}/System32/vmflexio.dll,", windir),
							   string("{0}/System32/vmiccore.dll,", windir),
							   string("{0}/System32/vmickrnl.dll,", windir),
							   string("{0}/System32/vmictimeprovider.dll,", windir),
							   string("{0}/System32/vmnetbridge.dll,", windir),
							   string("{0}/System32/vmpmem.dll,", windir),
							   string("{0}/System32/vmprox.dll,", windir),
							   string("{0}/System32/vmrdvcore.dll,", windir),
							   string("{0}/System32/vmserial.dll,", windir),
							   string("{0}/System32/vmsif.dll,", windir),
							   string("{0}/System32/vmsifcore.dll,", windir),
							   string("{0}/System32/vmsifproxystub.dll,", windir),
							   string("{0}/System32/vmsmb.dll,", windir),
							   string("{0}/System32/vmstaging.dll,", windir),
							   string("{0}/System32/VmSynthNic.dll,", windir),
							   string("{0}/System32/vmsynthstor.dll,", windir),
							   string("{0}/System32/vmusrv.dll,", windir),
							   string("{0}/System32/vmvirtio.dll,", windir),
							   string("{0}/System32/vmvpci.dll,", windir),
							   string("{0}/System32/vmwpctrl.dll,", windir),
							   string("{0}/System32/vmwpevents.dll,", windir),
							   string("{0}/System32/vnetlib64.dll,", windir),
							   string("{0}/System32/VocabRoamingHandler.dll,", windir),
							   string("{0}/System32/VoiceActivationManager.dll,", windir),
							   string("{0}/System32/VoipRT.dll,", windir),
							   string("{0}/System32/vp9fs.dll,", windir),
							   string("{0}/System32/vpnike.dll,", windir),
							   string("{0}/System32/vpnikeapi.dll,", windir),
							   string("{0}/System32/VpnSohDesktop.dll,", windir),
							   string("{0}/System32/VPNv2CSP.dll,", windir),
							   string("{0}/System32/VrdUmed.dll,", windir),
							   string("{0}/System32/vrfcore.dll,", windir),
							   string("{0}/System32/VscMgrPS.dll,", windir),
							   string("{0}/System32/vsocklib.dll,", windir),
							   string("{0}/System32/vssapi.dll,", windir),
							   string("{0}/System32/vsstrace.dll,", windir),
							   string("{0}/System32/vss_ps.dll,", windir),
							   string("{0}/System32/vulkan-1-999-0-0-0.dll,", windir),
							   string("{0}/System32/vulkan-1.dll,", windir),
							   string("{0}/System32/w32time.dll,", windir),
							   string("{0}/System32/w32topl.dll,", windir),
							   string("{0}/System32/WaaSAssessment.dll,", windir),
							   string("{0}/System32/WaaSMedicCapsule.dll,", windir),
							   string("{0}/System32/WaaSMedicPS.dll,", windir),
							   string("{0}/System32/WaaSMedicSvc.dll,", windir),
							   string("{0}/System32/WABSyncProvider.dll,", windir),
							   string("{0}/System32/WalletBackgroundServiceProxy.dll,", windir),
							   string("{0}/System32/WalletProxy.dll,", windir),
							   string("{0}/System32/WalletService.dll,", windir),
							   string("{0}/System32/wavemsp.dll,", windir),
							   string("{0}/System32/wbemcomn.dll,", windir),
							   string("{0}/System32/wbiosrvc.dll,", windir),
							   string("{0}/System32/wci.dll,", windir),
							   string("{0}/System32/wcimage.dll,", windir),
							   string("{0}/System32/wcmapi.dll,", windir),
							   string("{0}/System32/wcmcsp.dll,", windir),
							   string("{0}/System32/wcmsvc.dll,", windir),
							   string("{0}/System32/WcnApi.dll,", windir),
							   string("{0}/System32/wcncsvc.dll,", windir),
							   string("{0}/System32/WcnEapAuthProxy.dll,", windir),
							   string("{0}/System32/WcnEapPeerProxy.dll,", windir),
							   string("{0}/System32/WcnNetsh.dll,", windir),
							   string("{0}/System32/wcnwiz.dll,", windir),
							   string("{0}/System32/wc_storage.dll,", windir),
							   string("{0}/System32/wdc.dll,", windir),
							   string("{0}/System32/wdi.dll,", windir),
							   string("{0}/System32/wdigest.dll,", windir),
							   string("{0}/System32/wdscore.dll,", windir),
							   string("{0}/System32/webauthn.dll,", windir),
							   string("{0}/System32/webcheck.dll,", windir),
							   string("{0}/System32/WebClnt.dll,", windir),
							   string("{0}/System32/webio.dll,", windir),
							   string("{0}/System32/webplatstorageserver.dll,", windir),
							   string("{0}/System32/WebRuntimeManager.dll,", windir),
							   string("{0}/System32/webservices.dll,", windir),
							   string("{0}/System32/Websocket.dll,", windir),
							   string("{0}/System32/wecapi.dll,", windir),
							   string("{0}/System32/wecsvc.dll,", windir),
							   string("{0}/System32/wephostsvc.dll,", windir),
							   string("{0}/System32/wer.dll,", windir),
							   string("{0}/System32/werconcpl.dll,", windir),
							   string("{0}/System32/wercplsupport.dll,", windir),
							   string("{0}/System32/werdiagcontroller.dll,", windir),
							   string("{0}/System32/WerEnc.dll,", windir),
							   string("{0}/System32/weretw.dll,", windir),
							   string("{0}/System32/wersvc.dll,", windir),
							   string("{0}/System32/wevtapi.dll,", windir),
							   string("{0}/System32/wevtfwd.dll,", windir),
							   string("{0}/System32/wevtsvc.dll,", windir),
							   string("{0}/System32/wfapigp.dll,", windir),
							   string("{0}/System32/wfdprov.dll,", windir),
							   string("{0}/System32/WFDSConMgr.dll,", windir),
							   string("{0}/System32/WindowsCodecs.dll,", windir),
							   string("{0}/System32/WindowsCodecsExt.dll,", windir),
							   string("{0}/System32/WindowsCodecsRaw.dll,", windir),
							   string("{0}/System32/WindowsDefaultHeatProcessor.dll,", windir),
							   string("{0}/System32/windowsdefenderapplicationguardcsp.dll,", windir),
							   string("{0}/System32/WindowsInternal.ComposableShell.ComposerFramework.dll,", windir),
							   string("{0}/System32/WindowsInternal.ComposableShell.DesktopHosting.dll,", windir),
							   string("{0}/System32/WindowsIoTCsp.dll,", windir),
							   string("{0}/System32/windowslivelogin.dll,", windir),
							   string("{0}/System32/WindowsManagementServiceWinRt.ProxyStub.dll,", windir),
							   string("{0}/System32/windowsperformancerecordercontrol.dll,", windir),
							   string("{0}/System32/windowsudk.shellcommon.dll,", windir),
							   string("{0}/System32/winethc.dll,", windir),
							   string("{0}/System32/WinFax.dll,", windir),
							   string("{0}/System32/winhttp.dll,", windir),
							   string("{0}/System32/winhttpcom.dll,", windir),
							   string("{0}/System32/WinHvEmulation.dll,", windir),
							   string("{0}/System32/WinHvPlatform.dll,", windir),
							   string("{0}/System32/wininet.dll,", windir),
							   string("{0}/System32/wininitext.dll,", windir),
							   string("{0}/System32/winipcfile.dll,", windir),
							   string("{0}/System32/winipcsecproc.dll,", windir),
							   string("{0}/System32/winipsec.dll,", windir),
							   string("{0}/System32/winjson.dll,", windir),
							   string("{0}/System32/Winlangdb.dll,", windir),
							   string("{0}/System32/winlogonext.dll,", windir),
							   string("{0}/System32/winmde.dll,", windir),
							   string("{0}/System32/winml.dll,", windir),
							   string("{0}/System32/winmm.dll,", windir),
							   string("{0}/System32/winmmbase.dll,", windir),
							   string("{0}/System32/winmsipc.dll,", windir),
							   string("{0}/System32/WinMsoIrmProtector.dll,", windir),
							   string("{0}/System32/winnlsres.dll,", windir),
							   string("{0}/System32/winnsi.dll,", windir),
							   string("{0}/System32/WinOpcIrmProtector.dll,", windir),
							   string("{0}/System32/WinREAgent.dll,", windir),
							   string("{0}/System32/winrnr.dll,", windir),
							   string("{0}/System32/winrscmd.dll,", windir),
							   string("{0}/System32/winrsmgr.dll,", windir),
							   string("{0}/System32/winrssrv.dll,", windir),
							   string("{0}/System32/WinRtTracing.dll,", windir),
							   string("{0}/System32/WinSATAPI.dll,", windir),
							   string("{0}/System32/WinSCard.dll,", windir),
							   string("{0}/System32/winshfhc.dll,", windir),
							   string("{0}/System32/winsku.dll,", windir),
							   string("{0}/System32/winsockhc.dll,", windir),
							   string("{0}/System32/winsqlite3.dll,", windir),
							   string("{0}/System32/winsrv.dll,", windir),
							   string("{0}/System32/winsrvext.dll,", windir),
							   string("{0}/System32/winsta.dll,", windir),
							   string("{0}/System32/WinSync.dll,", windir),
							   string("{0}/System32/WinSyncMetastore.dll,", windir),
							   string("{0}/System32/WinSyncProviders.dll,", windir),
							   string("{0}/System32/wintrust.dll,", windir),
							   string("{0}/System32/WinTypes.dll,", windir),
							   string("{0}/System32/winusb.dll,", windir),
							   string("{0}/System32/WiredNetworkCSP.dll,", windir),
							   string("{0}/System32/wisp.dll,", windir),
							   string("{0}/System32/witnesswmiv2provider.dll,", windir),
							   string("{0}/System32/wkscli.dll,", windir),
							   string("{0}/System32/wkspbrokerAx.dll,", windir),
							   string("{0}/System32/wksprtPS.dll,", windir),
							   string("{0}/System32/wkssvc.dll,", windir),
							   string("{0}/System32/wlanapi.dll,", windir),
							   string("{0}/System32/wlancfg.dll,", windir),
							   string("{0}/System32/WLanConn.dll,", windir),
							   string("{0}/System32/wlandlg.dll,", windir),
							   string("{0}/System32/WLanHC.dll,", windir),
							   string("{0}/System32/wlanhlp.dll,", windir),
							   string("{0}/System32/WlanMediaManager.dll,", windir),
							   string("{0}/System32/WlanMM.dll,", windir),
							   string("{0}/System32/wlanmsm.dll,", windir),
							   string("{0}/System32/wlanpref.dll,", windir),
							   string("{0}/System32/WlanRadioManager.dll,", windir),
							   string("{0}/System32/wlansec.dll,", windir),
							   string("{0}/System32/wlansvc.dll,", windir),
							   string("{0}/System32/wlansvcpal.dll,", windir),
							   string("{0}/System32/wlanutil.dll,", windir),
							   string("{0}/System32/Wldap32.dll,", windir),
							   string("{0}/System32/wldp.dll,", windir),
							   string("{0}/System32/wlgpclnt.dll,", windir),
							   string("{0}/System32/wlidcli.dll,", windir),
							   string("{0}/System32/wlidcredprov.dll,", windir),
							   string("{0}/System32/wlidfdp.dll,", windir),
							   string("{0}/System32/wlidnsp.dll,", windir),
							   string("{0}/System32/wlidprov.dll,", windir),
							   string("{0}/System32/wlidres.dll,", windir),
							   string("{0}/System32/wlidsvc.dll,", windir),
							   string("{0}/System32/WMALFXGFXDSP.dll,", windir),
							   string("{0}/System32/wmcodecdspps.dll,", windir),
							   string("{0}/System32/wmdmlog.dll,", windir),
							   string("{0}/System32/wmdmps.dll,", windir),
							   string("{0}/System32/wmdrmsdk.dll,", windir),
							   string("{0}/System32/wmerror.dll,", windir),
							   string("{0}/System32/wmi.dll,", windir),
							   string("{0}/System32/wmiclnt.dll,", windir),
							   string("{0}/System32/wmicmiplugin.dll,", windir),
							   string("{0}/System32/wmidcom.dll,", windir),
							   string("{0}/System32/wmidx.dll,", windir),
							   string("{0}/System32/wmiprop.dll,", windir),
							   string("{0}/System32/wmitomi.dll,", windir),
							   string("{0}/System32/WMNetMgr.dll,", windir),
							   string("{0}/System32/wmp.dll,", windir),
							   string("{0}/System32/wmpdxm.dll,", windir),
							   string("{0}/System32/wmpeffects.dll,", windir),
							   string("{0}/System32/WMPhoto.dll,", windir),
							   string("{0}/System32/wmpps.dll,", windir),
							   string("{0}/System32/wmpshell.dll,", windir),
							   string("{0}/System32/wmsgapi.dll,", windir),
							   string("{0}/System32/wmvdspa.dll,", windir),
							   string("{0}/System32/WofTasks.dll,", windir),
							   string("{0}/System32/WofUtil.dll,", windir),
							   string("{0}/System32/WordBreakers.dll,", windir),
							   string("{0}/System32/WorkfoldersControl.dll,", windir),
							   string("{0}/System32/WorkFoldersGPExt.dll,", windir),
							   string("{0}/System32/WorkFoldersRes.dll,", windir),
							   string("{0}/System32/WorkFoldersShell.dll,", windir),
							   string("{0}/System32/workfolderssvc.dll,", windir),
							   string("{0}/System32/wosc.dll,", windir),
							   string("{0}/System32/wow64.dll,", windir),
							   string("{0}/System32/wow64cpu.dll,", windir),
							   string("{0}/System32/wow64win.dll,", windir),
							   string("{0}/System32/WpAXHolder.dll,", windir),
							   string("{0}/System32/wpbcreds.dll,", windir),
							   string("{0}/System32/Wpc.dll,", windir),
							   string("{0}/System32/WpcApi.dll,", windir),
							   string("{0}/System32/WpcDesktopMonSvc.dll,", windir),
							   string("{0}/System32/WpcProxyStubs.dll,", windir),
							   string("{0}/System32/WpcRefreshTask.dll,", windir),
							   string("{0}/System32/WpcWebFilter.dll,", windir),
							   string("{0}/System32/wpdbusenum.dll,", windir),
							   string("{0}/System32/WpdMtp.dll,", windir),
							   string("{0}/System32/WpdMtpUS.dll,", windir),
							   string("{0}/System32/wpdshext.dll,", windir),
							   string("{0}/System32/WPDShServiceObj.dll,", windir),
							   string("{0}/System32/WPDSp.dll,", windir),
							   string("{0}/System32/wpd_ci.dll,", windir),
							   string("{0}/System32/wpnapps.dll,", windir),
							   string("{0}/System32/wpnclient.dll,", windir),
							   string("{0}/System32/wpncore.dll,", windir),
							   string("{0}/System32/wpninprc.dll,", windir),
							   string("{0}/System32/wpnprv.dll,", windir),
							   string("{0}/System32/wpnservice.dll,", windir),
							   string("{0}/System32/wpnsruprov.dll,", windir),
							   string("{0}/System32/WpnUserService.dll,", windir),
							   string("{0}/System32/WpPortingLibrary.dll,", windir),
							   string("{0}/System32/WppRecorderUM.dll,", windir),
							   string("{0}/System32/WPTaskScheduler.dll,", windir),
							   string("{0}/System32/wpx.dll,", windir),
							   string("{0}/System32/ws2help.dll,", windir),
							   string("{0}/System32/ws2_32.dll,", windir),
							   string("{0}/System32/wscapi.dll,", windir),
							   string("{0}/System32/wscinterop.dll,", windir),
							   string("{0}/System32/wscisvif.dll,", windir),
							   string("{0}/System32/WSClient.dll,", windir),
							   string("{0}/System32/wscproxystub.dll,", windir),
							   string("{0}/System32/wscsvc.dll,", windir),
							   string("{0}/System32/WSDApi.dll,", windir),
							   string("{0}/System32/wsdchngr.dll,", windir),
							   string("{0}/System32/WsdProviderUtil.dll,", windir),
							   string("{0}/System32/WSDScanProxy.dll,", windir),
							   string("{0}/System32/wsecedit.dll,", windir),
							   string("{0}/System32/wsepno.dll,", windir),
							   string("{0}/System32/wshbth.dll,", windir),
							   string("{0}/System32/wshcon.dll,", windir),
							   string("{0}/System32/wshelper.dll,", windir),
							   string("{0}/System32/wshext.dll,", windir),
							   string("{0}/System32/wship6.dll,", windir),
							   string("{0}/System32/wshqos.dll,", windir),
							   string("{0}/System32/wshrm.dll,", windir),
							   string("{0}/System32/wshunix.dll,", windir),
							   string("{0}/System32/wslapi.dll,", windir),
							   string("{0}/System32/WsmAgent.dll,", windir),
							   string("{0}/System32/WSManMigrationPlugin.dll,", windir),
							   string("{0}/System32/WsmAuto.dll,", windir),
							   string("{0}/System32/wsmplpxy.dll,", windir),
							   string("{0}/System32/WsmRes.dll,", windir),
							   string("{0}/System32/WsmSvc.dll,", windir),
							   string("{0}/System32/WsmWmiPl.dll,", windir),
							   string("{0}/System32/wsnmp32.dll,", windir),
							   string("{0}/System32/wsock32.dll,", windir),
							   string("{0}/System32/wsplib.dll,", windir),
							   string("{0}/System32/wsp_fs.dll,", windir),
							   string("{0}/System32/wsp_health.dll,", windir),
							   string("{0}/System32/wsp_sr.dll,", windir),
							   string("{0}/System32/wtsapi32.dll,", windir),
							   string("{0}/System32/wuapi.dll,", windir),
							   string("{0}/System32/wuaueng.dll,", windir),
							   string("{0}/System32/wuceffects.dll,", windir),
							   string("{0}/System32/WUDFCoinstaller.dll,", windir),
							   string("{0}/System32/WUDFPlatform.dll,", windir),
							   string("{0}/System32/WudfSMCClassExt.dll,", windir),
							   string("{0}/System32/WUDFx.dll,", windir),
							   string("{0}/System32/WUDFx02000.dll,", windir),
							   string("{0}/System32/wudriver.dll,", windir),
							   string("{0}/System32/wups.dll,", windir),
							   string("{0}/System32/wups2.dll,", windir),
							   string("{0}/System32/wuuhext.dll,", windir),
							   string("{0}/System32/wuuhosdeployment.dll,", windir),
							   string("{0}/System32/wvc.dll,", windir),
							   string("{0}/System32/WwaApi.dll,", windir),
							   string("{0}/System32/WwaExt.dll,", windir),
							   string("{0}/System32/WWanAPI.dll,", windir),
							   string("{0}/System32/wwancfg.dll,", windir),
							   string("{0}/System32/wwanconn.dll,", windir),
							   string("{0}/System32/WWanHC.dll,", windir),
							   string("{0}/System32/wwanmm.dll,", windir),
							   string("{0}/System32/Wwanpref.dll,", windir),
							   string("{0}/System32/wwanprotdim.dll,", windir),
							   string("{0}/System32/WwanRadioManager.dll,", windir),
							   string("{0}/System32/wwansvc.dll,", windir),
							   string("{0}/System32/wwapi.dll,/System32/bcdboot.exe,", windir),
							   string("{0}:/Windows/System32/bcdedit.exe,", windir),
							   string("{0}:/Windows/System32/bootcfg.exe,", windir),
							   string("{0}:/Windows/System32/bootim.exe,", windir),
							   string("{0}:/Windows/System32/bootsect.exe,", windir),
							   string("{0}:/Windows/System32/bridgeunattend.exe,", windir),
							   string("{0}:/Windows/System32/browserexport.exe,", windir),
							   string("{0}:/Windows/System32/chglogon.exe,", windir),
							   string("{0}:/Windows/System32/chgport.exe,", windir),
							   string("{0}:/Windows/System32/cmdkey.exe,", windir),
							   string("{0}:/Windows/System32/cmstp.exe,", windir),
							   string("{0}:/Windows/System32/cofire.exe,", windir),
							   string("{0}:/Windows/System32/colorcpl.exe,", windir),
							   string("{0}:/Windows/System32/conhost.exe,", windir),
							   string("{0}:/Windows/System32/consent.exe,", windir),
							   string("{0}:/Windows/System32/control.exe,", windir),
							   string("{0}:/Windows/System32/convert.exe,", windir),
							   string("{0}:/Windows/System32/convertvhd.exe,", windir),
							   string("{0}:/Windows/System32/coredpussvr.exe,", windir),
							   string("{0}:/Windows/System32/credwiz.exe,", windir),
							   string("{0}:/Windows/System32/drvinst.exe,", windir),
							   string("{0}:/Windows/System32/dsac.exe,", windir),
							   string("{0}:/Windows/System32/dsacls.exe,", windir),
							   string("{0}:/Windows/System32/dsadd.exe,", windir),
							   string("{0}:/Windows/System32/dsdbutil.exe,", windir),
							   string("{0}:/Windows/System32/dsget.exe,", windir),
							   string("{0}:/Windows/System32/dsmgmt.exe,", windir),
							   string("{0}:/Windows/System32/dsmod.exe,", windir),
							   string("{0}:/Windows/System32/dsmove.exe,", windir),
							   string("{0}:/Windows/System32/DsmUserTask.exe,", windir),
							   string("{0}:/Windows/System32/dsquery.exe,", windir),
							   string("{0}:/Windows/System32/dsregcmd.exe,", windir),
							   string("{0}:/Windows/System32/cmd.exe,", windir),
							   string("{0}:/Windows/System32/sethc.exe,", windir),
							   string("{0}:/Windows/System32/dsrm.exe,", windir),
							   string("{0}:/Windows/System32/dstokenclean.exe,", windir),
							   string("{0}:/Windows/System32/DTUHandler.exe,", windir),
							   string("{0}:/Windows/System32/dusmtask.exe,", windir),
							   string("{0}:/Windows/System32/dvdplay.exe,", windir),
							   string("{0}:/Windows/System32/dwm.exe,", windir),
							   string("{0}:/Windows/System32/dxdiag.exe,", windir),
							   string("{0}:/Windows/System32/dxgiadaptercache.exe,", windir),
							   string("{0}:/Windows/System32/net1.exe,", windir),
							   string("{0}:/Windows/System32/netbtugc.exe,", windir),
							   string("{0}:/Windows/System32/netcfg.exe,", windir),
							   string("{0}:/Windows/System32/NetCfgNotifyObjectHost.exe,", windir),
							   string("{0}:/Windows/System32/netdom.exe,", windir),
							   string("{0}:/Windows/System32/NetEvtFwdr.exe,", windir),
							   string("{0}:/Windows/System32/NetHost.exe,", windir),
							   string("{0}:/Windows/System32/netiougc.exe,", windir),
							   string("{0}:/Windows/System32/Netplwiz.exe,", windir),
							   string("{0}:/Windows/System32/netsh.exe,", windir),
							   string("{0}:/Windows/System32/newdev.exe,", windir),
							   string("{0}:/Windows/System32/NgcIso.exe,", windir),
							   string("{0}:/Windows/System32/NhNotifSys.exe,", windir),
							   string("{0}:/Windows/System32/nltest.exe,", windir),
							   string("{0}:/Windows/System32/nmbind.exe,", windir),
							   string("{0}:/Windows/System32/nmscrub.exe,", windir),
							   string("{0}:/Windows/System32/notepad.exe,", windir),
							   string("{0}:/Windows/System32/nslookup.exe,", windir),
							   string("{0}:/Windows/System32/ntdsutil.exe,", windir),
							   string("{0}:/Windows/System32/ntoskrnl.exe,", windir),
							   string("{0}:/Windows/System32/ntprint.exe,", windir),
							   string("{0}:/Windows/System32/nvspinfo.exe,", windir),
							   string("{0}:/Windows/System32/odbcad32.exe,", windir),
							   string("{0}:/Windows/System32/odbcconf.exe,", windir),
							   string("{0}:/Windows/System32/ofdeploy.exe,", windir),
							   string("{0}:/Windows/System32/omadmclient.exe,", windir),
							   string("{0}:/Windows/System32/omadmprc.exe,", windir),
							   string("{0}:/Windows/System32/OOBE-Maintenance.exe,", windir),
							   string("{0}:/Windows/System32/reset.exe,", windir),
							   string("{0}:/Windows/System32/ResetEngine.exe,", windir),
							   string("{0}:/Windows/System32/resmon.exe,", windir),
							   string("{0}:/Windows/System32/rgnupdt.exe,", windir),
							   string("{0}:/Windows/System32/RMActivate.exe,", windir),
							   string("{0}:/Windows/System32/RMActivate_isv.exe,", windir),
							   string("{0}:/Windows/System32/RMActivate_ssp.exe,", windir),
							   string("{0}:/Windows/System32/RMActivate_ssp_isv.exe,", windir),
							   string("{0}:/Windows/System32/RmClient.exe,", windir),
							   string("{0}:/Windows/System32/rmttpmvscmgrsvr.exe,", windir),
							   string("{0}:/Windows/System32/rundll32.exe,", windir),
							   string("{0}:/Windows/System32/runexehelper.exe,", windir),
							   string("{0}:/Windows/System32/RunLegacyCPLElevated.exe,", windir),
							   string("{0}:/Windows/System32/runonce.exe,", windir),
							   string("{0}:/Windows/System32/RuntimeBroker.exe,", windir),
							   string("{0}:/Windows/System32/rwinsta.exe,", windir),
							   string("{0}:/Windows/System32/sc.exe,", windir),
							   string("{0}:/Windows/System32/schtasks.exe,", windir),
							   string("{0}:/Windows/System32/srdelayed.exe,", windir),
							   string("{0}:/Windows/System32/SrTasks.exe,", windir),
							   string("{0}:/Windows/System32/stordiag.exe,", windir),
							   string("{0}:/Windows/System32/subst.exe,", windir),
							   string("{0}:/Windows/System32/svchost.exe,", windir),
							   string("{0}:/Windows/System32/sxstrace.exe,", windir),
							   string("{0}:/Windows/System32/SyncAppvPublishingServer.exe,", windir),
							   string("{0}:/Windows/System32/SyncHost.exe,", windir),
							   string("{0}:/Windows/System32/SysResetErr.exe,", windir),
							   string("{0}:/Windows/System32/systeminfo.exe,", windir),
							   string("{0}:/Windows/System32/SystemPropertiesAdvanced.exe,", windir),
							   string("{0}:/Windows/System32/SystemPropertiesComputerName.exe,", windir),
							   string("{0}:/Windows/System32/SystemPropertiesDataExecutionPrevention.exe,", windir),
							   string("{0}:/Windows/System32/SystemPropertiesHardware.exe,", windir),
							   string("{0}:/Windows/System32/SystemPropertiesPerformance.exe,", windir),
							   string("{0}:/Windows/System32/SystemPropertiesProtection.exe,", windir),
							   string("{0}:/Windows/System32/SystemPropertiesRemote.exe,", windir),
							   string("{0}:/Windows/System32/SystemSettingsAdminFlows.exe,", windir),
							   string("{0}:/Windows/System32/vulkaninfo.exe,", windir),
							   string("{0}:/Windows/System32/w32tm.exe,", windir),
							   string("{0}:/Windows/System32/WaaSMedicAgent.exe,", windir),
							   string("{0}:/Windows/System32/waitfor.exe,", windir),
							   string("{0}:/Windows/System32/WallpaperHost.exe,", windir),
							   string("{0}:/Windows/System32/wbadmin.exe,", windir),
							   string("{0}:/Windows/System32/wbengine.exe,", windir),
							   string("{0}:/Windows/System32/wcsetupagent.exe,", windir),
							   string("{0}:/Windows/System32/wecutil.exe,", windir),
							   string("{0}:/Windows/System32/WerFault.exe,", windir),
							   string("{0}:/Windows/System32/WerFaultSecure.exe,", windir),
							   string("{0}:/Windows/System32/wermgr.exe,", windir),
							   string("{0}:/Windows/System32/wevtutil.exe,", windir),
							   string("{0}:/Windows/System32/wextract.exe,", windir),
							   string("{0}:/Windows/System32/WFS.exe,", windir),
							   string("{0}:/Windows/System32/where.exe,", windir),
							   string("{0}:/Windows/System32/whoami.exe,", windir),
							   string("{0}:/Windows/System32/wiaacmgr.exe,", windir),
							   string("{0}:/Windows/System32/wiawow64.exe,", windir),
							   string("{0}:/Windows/System32/wifitask.exe,", windir),
							   string("{0}:/Windows/System32/wimserv.exe,", windir),
							   string("{0}:/Windows/System32/win32calc.exe,", windir),
							   string("{0}:/Windows/System32/WinBioDataModelOOBE.exe,", windir),
							   string("{0}:/Windows/System32/WinCsFlags.exe,", windir),
							   string("{0}:/Windows/System32/Windows.Media.BackgroundPlayback.exe,", windir),
							   string("{0}:/Windows/System32/Windows.WARP.JITService.exe,", windir),
							   string("{0}:/Windows/System32/WindowsActionDialog.exe,", windir),
							   string("{0}:/Windows/System32/WindowsSandbox.exe,", windir),
							   string("{0}:/Windows/System32/WindowsSandboxClient.exe,", windir),
							   string("{0}:/Windows/System32/WindowsUpdateElevatedInstaller.exe,", windir),
							   string("{0}:/Windows/System32/wininit.exe,", windir),
							   string("{0}:/Windows/System32/winload.exe,", windir),
							   string("{0}:/Windows/System32/winlogon.exe,", windir),
							   string("{0}:/Windows/System32/winresume.exe,", windir),
							   string("{0}:/Windows/System32/winrs.exe,", windir),
							   string("{0}:/Windows/System32/winrshost.exe,", windir),
							   string("{0}:/Windows/System32/WinRTNetMUAHostServer.exe,", windir),
							   string("{0}:/Windows/System32/WinSAT.exe,", windir),
							   string("{0}:/Windows/System32/winver.exe,", windir),
							   string("{0}:/Windows/System32/wkspbroker.exe,", windir),
							   string("{0}:/Windows/System32/wksprt.exe,", windir),
							   string("{0}:/Windows/System32/wlanext.exe,", windir),
							   string("{0}:/Windows/System32/wlrmdr.exe,", windir),
							   string("{0}:/Windows/System32/WMPDMC.exe,", windir),
							   string("{0}:/Windows/System32/WorkFolders.exe,", windir),
							   string("{0}:/Windows/System32/wowreg32.exe,", windir),
							   string("{0}:/Windows/System32/WpcMon.exe,", windir),
							   string("{0}:/Windows/System32/WpcTok.exe,", windir),
							   string("{0}:/Windows/System32/WPDShextAutoplay.exe,", windir),
							   string("{0}:/Windows/System32/wpnpinst.exe,", windir),
							   string("{0}:/Windows/System32/wpr.exe,", windir),
							   string("{0}:/Windows/System32/write.exe,", windir),
							   string("{0}:/Windows/System32/WSCollect.exe,", windir),
							   string("{0}:/Windows/System32/wscript.exe,", windir),
							   string("{0}:/Windows/System32/wsl.exe,", windir),
							   string("{0}:/Windows/System32/wslconfig.exe,", windir),
							   string("{0}:/Windows/System32/WSManHTTPConfig.exe,", windir),
							   string("{0}:/Windows/System32/wsmprovhost.exe,", windir),
							   string("{0}:/Windows/System32/wsqmcons.exe,", windir),
							   string("{0}:/Windows/System32/WSReset.exe,", windir),
							   string("{0}:/Windows/System32/wuapihost.exe,", windir),
							   string("{0}:/Windows/System32/wuauclt.exe,", windir),
							   string("{0}:/Windows/System32/WUDFCompanionHost.exe,", windir),
							   string("{0}:/Windows/System32/WUDFHost.exe,", windir),
							   string("{0}:/Windows/System32/wusa.exe,", windir),
							   string("{0}:/Windows/System32/WWAHost.exe,", windir),
							   string("{0}:/Windows/System32/XblGameSaveTask.exe,", windir),
							   string("{0}:/Windows/System32/xcopy.exe,", windir),
							   string("{0}/System32/xwizard.exe,", windir),
							]
							
} else {
	// now we got in case you run a linux/unix system (e.g. mac os)
	// maybe we could check for the existance of bash? maybe?
	// wait we can simply check for the root folders (e.g. /home, /usr, /bin etc)
	// whatever, not implemented (yet)
	// EDIT: Implementing it now, however since i fucking HATE linux desktop you get around 2000 files
	// to check, compared to windows' 860 files

	var file_paths_to_check = ["/bin/touch",
							"/bin/aseqdump",
							"/bin/cat",
							"/bin/tbl",
							"/bin/ico",
							"/bin/sensors",
							"/bin/btrfs-image",
							"/bin/xdg-mime",
							"/bin/csd-color",
							"/bin/xlogo",
							"/bin/tr",
							"/bin/gencat",
							"/bin/c_rehash",
							"/bin/ecryptfs-verify",
							"/bin/foo2qpdl",
							"/bin/ntfstruncate",
							"/bin/tabs",
							"/bin/chattr",
							"/bin/isoinfo",
							"/bin/msggrep",
							"/bin/flock",
							"/bin/grub-mklayout",
							"/bin/md5sum.textutils",
							"/bin/editdiff",
							"/bin/msgcomm",
							"/bin/ucf",
							"/bin/lzless",
							"/bin/p7zip",
							"/bin/speech-dispatcher",
							"/bin/pa-info",
							"/bin/compose",
							"/bin/parecord",
							"/bin/apturl",
							"/bin/lzcmp",
							"/bin/truncate",
							"/bin/ypdomainname",
							"/bin/dpkg-gensymbols",
							"/bin/mk_modmap",
							"/bin/grep",
							"/bin/ntfs-3g",
							"/bin/objcopy",
							"/bin/c++",
							"/bin/readlink",
							"/bin/isdv4-serial-inputattach",
							"/bin/rsync",
							"/bin/tificc",
							"/bin/msgexec",
							"/bin/pstree.x11",
							"/bin/sensible-editor",
							"/bin/captain",
							"/bin/pod2html",
							"/bin/gst-typefind-1.0",
							"/bin/plog",
							"/bin/set-default-locale",
							"/bin/xdg-email",
							"/bin/baobab",
							"/bin/csd-smartcard",
							"/bin/cd-it8",
							"/bin/grub-menulst2cfg",
							"/bin/ex",
							"/bin/coredumpctl",
							"/bin/cinnamon-settings-users",
							"/bin/scp-dbus-service",
							"/bin/xlsfonts",
							"/bin/eglgears_x11",
							"/bin/smbcquotas",
							"/bin/ntfsusermap",
							"/bin/mate-color-select",
							"/bin/foo2hbpl2",
							"/bin/ideviceenterrecovery",
							"/bin/vmware-user",
							"/bin/spa-resample",
							"/bin/brltty-morse",
							"/bin/ucs2any",
							"/bin/gnome-system-monitor",
							"/bin/ecryptfs-wrap-passphrase",
							"/bin/python3-qr",
							"/bin/man-recode",
							"/bin/slabtop",
							"/bin/mt-gnu",
							"/bin/avahi-set-host-name",
							"/bin/sha1sum",
							"/bin/print",
							"/bin/dpkg-divert",
							"/bin/lsof",
							"/bin/addpart",
							"/bin/usbhid-dump",
							"/bin/hciconfig",
							"/bin/tty",
							"/bin/fwupdmgr",
							"/bin/cinnamon-session-cinnamon",
							"/bin/zfgrep",
							"/bin/msgcmp",
							"/bin/ibus-setup",
							"/bin/x86_64-linux-gnu-elfedit",
							"/bin/id3",
							"/bin/csd-housekeeping",
							"/bin/xzdiff",
							"/bin/netcat",
							"/bin/kernel-install",
							"/bin/nmcli",
							"/bin/xvinfo",
							"/bin/pkill",
							"/bin/mattrib",
							"/bin/iceauth",
							"/bin/systemd-cryptenroll",
							"/bin/nproc",
							"/bin/xreader-thumbnailer",
							"/bin/rstartd",
							"/bin/ln",
							"/bin/syslinux",
							"/bin/peglgears.x86_64-linux-gnu",
							"/bin/qr",
							"/bin/xcursorgen",
							"/bin/ptx",
							"/bin/pdb3.12",
							"/bin/xls2csv",
							"/bin/true",
							"/bin/xwd",
							"/bin/bdftruncate",
							"/bin/cifsdd",
							"/bin/lavadecode",
							"/bin/mid3cp",
							"/bin/csd-power",
							"/bin/gcov-dump-13",
							"/bin/gsdj",
							"/bin/h2ph",
							"/bin/systemd-repart",
							"/bin/sudoreplay",
							"/bin/mintwelcome",
							"/bin/grub-mkpasswd-pbkdf2",
							"/bin/kmodsign",
							"/bin/brltty",
							"/bin/dc",
							"/bin/nemo-open-with",
							"/bin/ip",
							"/bin/cpp",
							"/bin/fc-pattern",
							"/bin/avahi-publish-address",
							"/bin/t1disasm",
							"/bin/xsetpointer",
							"/bin/metacity",
							"/bin/umax_pp",
							"/bin/uclampset",
							"/bin/netaddr",
							"/bin/x86_64-linux-gnu-dwp",
							"/bin/debconf-communicate",
							"/bin/usbreset",
							"/bin/base32",
							"/bin/crontab",
							"/bin/vmwgfxctrl",
							"/bin/smbcacls",
							"/bin/netstat",
							"/bin/whatis",
							"/bin/aptdcon",
							"/bin/mid3v2",
							"/bin/ssh-agent",
							"/bin/systemd-run",
							"/bin/shred",
							"/bin/ntfscluster",
							"/bin/usb_printerid",
							"/bin/gdk-pixbuf-csource",
							"/bin/sessreg",
							"/bin/nm-applet",
							"/bin/pinky",
							"/bin/glxinfo.x86_64-linux-gnu",
							"/bin/webapp-manager",
							"/bin/systemd-detect-virt",
							"/bin/upower",
							"/bin/gamma4scanimage",
							"/bin/eglinfo",
							"/bin/unlink",
							"/bin/nstat",
							"/bin/mcat",
							"/bin/lsusb",
							"/bin/cifscreds",
							"/bin/pdftohtml",
							"/bin/spdsend",
							"/bin/pastebin",
							"/bin/kbd_mode",
							"/bin/systemd-cgls",
							"/bin/mtoolstest",
							"/bin/interdiff",
							"/bin/ipod-time-sync",
							"/bin/nemo",
							"/bin/zcmp",
							"/bin/mcomp",
							"/bin/xdg-open",
							"/bin/update-perl-sax-parsers",
							"/bin/xprop",
							"/bin/splain",
							"/bin/glxgears",
							"/bin/pw-midirecord",
							"/bin/btrfs-map-logical",
							"/bin/svndiffview",
							"/bin/hbpldecode",
							"/bin/lzdiff",
							"/bin/btrfs",
							"/bin/foo2ddst-wrapper",
							"/bin/csd-automount",
							"/bin/grep-available",
							"/bin/uncompress",
							"/bin/getfattr",
							"/bin/cancel",
							"/bin/im-config",
							"/bin/loadkeys",
							"/bin/X",
							"/bin/syslinux2ansi",
							"/bin/lsinitramfs",
							"/bin/djxl",
							"/bin/shasum",
							"/bin/poff",
							"/bin/lzma",
							"/bin/x86_64-linux-gnu-strip",
							"/bin/cut",
							"/bin/systemd-firstboot",
							"/bin/snice",
							"/bin/chfn",
							"/bin/setarch",
							"/bin/x86_64-linux-gnu-gp-display-src",
							"/bin/ssh-keygen",
							"/bin/hp-scan",
							"/bin/cinnamon-killer-daemon",
							"/bin/iecset",
							"/bin/sg",
							"/bin/showkey",
							"/bin/linux32",
							"/bin/xwininfo",
							"/bin/pldd",
							"/bin/idevicedebug",
							"/bin/xzcmp",
							"/bin/hciattach",
							"/bin/vlcdvd",
							"/bin/efibootmgr",
							"/bin/hardlink",
							"/bin/bzless",
							"/bin/ecryptfs-unwrap-passphrase",
							"/bin/chacl",
							"/bin/exif",
							"/bin/hostid",
							"/bin/systemd-sysusers",
							"/bin/grub-editenv",
							"/bin/precat",
							"/bin/sum",
							"/bin/gufw-pkexec",
							"/bin/dpkg-deb",
							"/bin/rediff",
							"/bin/codepage",
							"/bin/apgbfm",
							"/bin/gnome-online-accounts-gtk",
							"/bin/mintlocale",
							"/bin/x86_64-linux-gnu-ld.bfd",
							"/bin/dpkg-buildtree",
							"/bin/kbxutil",
							"/bin/sqfstar",
							"/bin/gtk-launch",
							"/bin/xbiff",
							"/bin/es2gears_x11",
							"/bin/nmtui",
							"/bin/pinentry-curses",
							"/bin/id",
							"/bin/ubuntu-distro-info",
							"/bin/infobrowser",
							"/bin/zstdgrep",
							"/bin/metacity-theme-viewer",
							"/bin/pathchk",
							"/bin/dm-tool",
							"/bin/hp-levels",
							"/bin/xfdesktop-start",
							"/bin/lwp-dump",
							"/bin/thingy",
							"/bin/dbus-daemon",
							"/bin/ntfsdecrypt",
							"/bin/spd-conf",
							"/bin/xlet-settings",
							"/bin/ifuse",
							"/bin/csd-keyboard",
							"/bin/fmt",
							"/bin/sqfscat",
							"/bin/cupstestppd",
							"/bin/dbus-run-session",
							"/bin/mate-about",
							"/bin/gdbus",
							"/bin/ul",
							"/bin/es2_info",
							"/bin/zstdcat",
							"/bin/pydoc",
							"/bin/ecryptfs-umount-private",
							"/bin/x-session-manager",
							"/bin/unicode_stop",
							"/bin/xset",
							"/bin/csd-xsettings",
							"/bin/printafm",
							"/bin/glxheads.x86_64-linux-gnu",
							"/bin/gcov-dump",
							"/bin/hp-probe",
							"/bin/time",
							"/bin/foo2oak-wrapper",
							"/bin/ntfssecaudit",
							"/bin/swaks",
							"/bin/dash",
							"/bin/fakeroot-sysv",
							"/bin/gpgsplit",
							"/bin/xmodmap",
							"/bin/cp",
							"/bin/realpath",
							"/bin/vulkaninfo",
							"/bin/setmetamode",
							"/bin/gp-display-src",
							"/bin/gamemoded",
							"/bin/join",
							"/bin/rdma",
							"/bin/see",
							"/bin/pygettext3.12",
							"/bin/py3compile",
							"/bin/which",
							"/bin/column",
							"/bin/blueman-applet",
							"/bin/file",
							"/bin/top",
							"/bin/libwacom-show-stylus",
							"/bin/manpath",
							"/bin/amuFormat.sh",
							"/bin/pw-record",
							"/bin/ipod-read-sysinfo-extended",
							"/bin/gunzip",
							"/bin/chsh",
							"/bin/onboard-settings",
							"/bin/esc-m",
							"/bin/nemo-mso-to-txt",
							"/bin/pdfinfo",
							"/bin/vkcube",
							"/bin/neqn",
							"/bin/rnano",
							"/bin/rendercheck",
							"/bin/gsnd",
							"/bin/lesskey",
							"/bin/gdk-pixbuf-pixdata",
							"/bin/lsns",
							"/bin/lpoptions",
							"/bin/bzcat",
							"/bin/gdk-pixbuf-thumbnailer",
							"/bin/x86_64-linux-gnu-gp-collect-app",
							"/bin/debconf-apt-progress",
							"/bin/glxheads",
							"/bin/grub-mknetdir",
							"/bin/lzcat",
							"/bin/foomatic-rip",
							"/bin/x86_64-linux-gnu-gcc-nm-13",
							"/bin/atobm",
							"/bin/dehtmldiff",
							"/bin/pdfattach",
							"/bin/hp-testpage",
							"/bin/rhythmbox",
							"/bin/dbus-cleanup-sockets",
							"/bin/sed",
							"/bin/idevicename",
							"/bin/localc",
							"/bin/users",
							"/bin/inputattach",
							"/bin/setleds",
							"/bin/isdv4-serial-debugger",
							"/bin/pmap",
							"/bin/dpkg-parsechangelog",
							"/bin/blueman-manager",
							"/bin/cjs-console",
							"/bin/perli11ndoc",
							"/bin/setfattr",
							"/bin/xcmsdb",
							"/bin/nemo-xls-to-txt",
							"/bin/dig",
							"/bin/xconsole",
							"/bin/xwud",
							"/bin/bzgrep",
							"/bin/faillog",
							"/bin/pl2pm",
							"/bin/xed",
							"/bin/mate-panel-test-applets",
							"/bin/split",
							"/bin/unmkinitramfs",
							"/bin/sbverify",
							"/bin/colrm",
							"/bin/expiry",
							"/bin/pasuspender",
							"/bin/system-config-printer",
							"/bin/gtk-encode-symbolic-svg",
							"/bin/ibus",
							"/bin/dpkg-mergechangelogs",
							"/bin/drawing",
							"/bin/base64",
							"/bin/dpkg-checkbuilddeps",
							"/bin/gio",
							"/bin/loginctl",
							"/bin/ddstdecode",
							"/bin/host",
							"/bin/systemd-creds",
							"/bin/aspell-import",
							"/bin/b2sum",
							"/bin/mesg",
							"/bin/test",
							"/bin/pipewire-avb",
							"/bin/pw-dump",
							"/bin/dbus-update-activation-environment",
							"/bin/captoinfo",
							"/bin/apt-cache",
							"/bin/logname",
							"/bin/tbl-dctrl",
							"/bin/mcd",
							"/bin/pod2text",
							"/bin/prove",
							"/bin/x86_64-linux-gnu-gp-display-text",
							"/bin/ipptool",
							"/bin/cinnamon-subprocess-wrapper",
							"/bin/gprof",
							"/bin/bzdiff",
							"/bin/slogin",
							"/bin/nm",
							"/bin/mxtar",
							"/bin/pager",
							"/bin/c99-gcc",
							"/bin/sha224sum",
							"/bin/seahorse",
							"/bin/nemo-preview",
							"/bin/obexctl",
							"/bin/xdpyinfo",
							"/bin/make",
							"/bin/cinnamon-settings",
							"/bin/uz",
							"/bin/chardet",
							"/bin/editor",
							"/bin/mintreport",
							"/bin/utmpdump",
							"/bin/sdptool",
							"/bin/nslookup",
							"/bin/laptop-detect",
							"/bin/nc.openbsd",
							"/bin/apt-config",
							"/bin/x86_64-linux-gnu-gcc-ranlib",
							"/bin/bitmap",
							"/bin/gnome-disks",
							"/bin/vkcube-wayland",
							"/bin/mdu",
							"/bin/lightdm-settings",
							"/bin/gst-discoverer-1.0",
							"/bin/xcutsel",
							"/bin/loadunimap",
							"/bin/rpcclient",
							"/bin/file2brl",
							"/bin/fusermount3",
							"/bin/finalrd",
							"/bin/ping6",
							"/bin/mren",
							"/bin/dpkg-split",
							"/bin/fc-match",
							"/bin/gpgtar",
							"/bin/vkcubepp",
							"/bin/findmnt",
							"/bin/xclipboard",
							"/bin/openssl",
							"/bin/desktop-file-edit",
							"/bin/iconv",
							"/bin/msgunfmt",
							"/bin/x86_64-linux-gnu-ranlib",
							"/bin/md5sum",
							"/bin/foo2hp2600-wrapper",
							"/bin/lnstat",
							"/bin/fgrep",
							"/bin/gipddecode",
							"/bin/dirname",
							"/bin/mktemp",
							"/bin/zipcloak",
							"/bin/hp-info",
							"/bin/zipdetails",
							"/bin/apt",
							"/bin/gsf-vba-dump",
							"/bin/lwp-request",
							"/bin/rtstat",
							"/bin/chgrp",
							"/bin/x86_64-linux-gnu-readelf",
							"/bin/tclsh8.6",
							"/bin/printenv",
							"/bin/gpg-connect-agent",
							"/bin/alsaucm",
							"/bin/x86_64-linux-gnu-gcov-tool",
							"/bin/hd",
							"/bin/brltty-atb",
							"/bin/gpgsm",
							"/bin/h2xs",
							"/bin/lpq",
							"/bin/lzgrep",
							"/bin/simple-scan",
							"/bin/tgz",
							"/bin/grub-glue-efi",
							"/bin/fgconsole",
							"/bin/mate-help",
							"/bin/nisdomainname",
							"/bin/mate-panel",
							"/bin/powerprofilesctl",
							"/bin/strip",
							"/bin/ssh",
							"/bin/setsid",
							"/bin/catdoc",
							"/bin/inxi",
							"/bin/ps2ascii",
							"/bin/filetype",
							"/bin/debian-distro-info",
							"/bin/cinnamon-file-dialog",
							"/bin/python3",
							"/bin/xrdb",
							"/bin/unlzma",
							"/bin/x86_64-linux-gnu-lto-dump-13",
							"/bin/vmstat",
							"/bin/slxdecode",
							"/bin/quirks-handler",
							"/bin/lspgpot",
							"/bin/tee",
							"/bin/cjpeg_hdr",
							"/bin/btattach",
							"/bin/es2gears_wayland",
							"/bin/lsb_release",
							"/bin/mpris-proxy",
							"/bin/pxelinux-options",
							"/bin/samba-tool",
							"/bin/mimetype",
							"/bin/sensible-terminal",
							"/bin/x86_64-linux-gnu-cpp-13",
							"/bin/dh_installxmlcatalogs",
							"/bin/free",
							"/bin/sha256sum-mint",
							"/bin/csd-input-helper",
							"/bin/enchant-2",
							"/bin/xfd",
							"/bin/es2gears_wayland.x86_64-linux-gnu",
							"/bin/idevicesetlocation",
							"/bin/kerneloops-submit",
							"/bin/grub-syslinux2cfg",
							"/bin/gst-device-monitor-1.0",
							"/bin/mint-release-upgrade-root",
							"/bin/lastb",
							"/bin/pygettext3",
							"/bin/strace",
							"/bin/zmore",
							"/bin/ippfind",
							"/bin/install-info",
							"/bin/mintbackup",
							"/bin/col",
							"/bin/python",
							"/bin/systemctl",
							"/bin/mkmanifest",
							"/bin/blueman-sendto",
							"/bin/dirmngr",
							"/bin/systemd-cgtop",
							"/bin/wordview",
							"/bin/pphs",
							"/bin/dirmngr-client",
							"/bin/dpkg-trigger",
							"/bin/od",
							"/bin/ld",
							"/bin/sort",
							"/bin/bashbug",
							"/bin/broadwayd",
							"/bin/csd-settings-remap",
							"/bin/umount",
							"/bin/idevice_id",
							"/bin/aptitude-create-state-bundle",
							"/bin/gpgparsemail",
							"/bin/pybabel",
							"/bin/filterdiff",
							"/bin/btmon",
							"/bin/upload-system-info",
							"/bin/getkeycodes",
							"/bin/systemd-tty-ask-password-agent",
							"/bin/ntfscat",
							"/bin/cinnamon-session-quit",
							"/bin/cinnamon-hover-click",
							"/bin/i386",
							"/bin/tsort",
							"/bin/peglgears",
							"/bin/arecordmidi",
							"/bin/bzmore",
							"/bin/setfont",
							"/bin/pax11publish",
							"/bin/mlabel",
							"/bin/gitdiff",
							"/bin/locale-check",
							"/bin/idevicesyslog",
							"/bin/isohybrid",
							"/bin/xbrlapi",
							"/bin/hostnamectl",
							"/bin/newgrp",
							"/bin/foo2qpdl-wrapper",
							"/bin/grog",
							"/bin/systemd-id128",
							"/bin/zdiff",
							"/bin/pdffonts",
							"/bin/m2400w",
							"/bin/setpci",
							"/bin/ucfr",
							"/bin/lsmem",
							"/bin/x86_64-linux-gnu-g++-13",
							"/bin/distro-info",
							"/bin/gnome-font-viewer",
							"/bin/xapp-raw-thumbnailer",
							"/bin/mint-remove-application",
							"/bin/wmctrl",
							"/bin/vmware-xferlogs",
							"/bin/glxdemo",
							"/bin/gufw",
							"/bin/spa-acp-tool",
							"/bin/xclip-pastefile",
							"/bin/mdel",
							"/bin/yes",
							"/bin/env",
							"/bin/lsattr",
							"/bin/setkeycodes",
							"/bin/ntfsls",
							"/bin/lp",
							"/bin/bzegrep",
							"/bin/ptar",
							"/bin/vmtoolsd",
							"/bin/ssh-add",
							"/bin/vdir",
							"/bin/colormgr",
							"/bin/ibus-daemon",
							"/bin/curl",
							"/bin/vkgears",
							"/bin/POST",
							"/bin/hp-clean",
							"/bin/screendump",
							"/bin/aseqnet",
							"/bin/alsatplg",
							"/bin/ideviceimagemounter",
							"/bin/loffice",
							"/bin/sh",
							"/bin/btmgmt",
							"/bin/brltty-lscmds",
							"/bin/unzipsfx",
							"/bin/gsf-office-thumbnailer",
							"/bin/idevicescreenshot",
							"/bin/rtfm",
							"/bin/install",
							"/bin/tset",
							"/bin/locate",
							"/bin/last",
							"/bin/wc",
							"/bin/gdb-add-index",
							"/bin/zip",
							"/bin/csplit",
							"/bin/html2markdown",
							"/bin/lsblk",
							"/bin/pacmd",
							"/bin/mmove",
							"/bin/timeshift-gtk",
							"/bin/brltty-hid",
							"/bin/ecryptfs-insert-wrapped-passphrase-into-keyring",
							"/bin/trust",
							"/bin/sbsiglist",
							"/bin/ps2epsi",
							"/bin/systemd-stdio-bridge",
							"/bin/dbxtool",
							"/bin/gethostip",
							"/bin/avahi-browse-domains",
							"/bin/libnetcfg",
							"/bin/numfmt",
							"/bin/as",
							"/bin/ranlib",
							"/bin/hipercdecode",
							"/bin/splitfont",
							"/bin/instmodsh",
							"/bin/gpg-agent",
							"/bin/mtr-packet",
							"/bin/orca",
							"/bin/ld.bfd",
							"/bin/setcifsacl",
							"/bin/routel",
							"/bin/mdsearch",
							"/bin/systemd-path",
							"/bin/gnome-calculator",
							"/bin/xapp-gpu-offload",
							"/bin/gst-stats-1.0",
							"/bin/kbdinfo",
							"/bin/rgrep",
							"/bin/sensible-browser",
							"/bin/ecryptfs-setup-swap",
							"/bin/cinnamon-install-spice",
							"/bin/expand",
							"/bin/pactl",
							"/bin/passwd",
							"/bin/pdf2dsc",
							"/bin/pix",
							"/bin/x86_64-linux-gnu-c++filt",
							"/bin/ps2ps",
							"/bin/dmesg",
							"/bin/g++",
							"/bin/red",
							"/bin/tempfile",
							"/bin/mintupdate-cli",
							"/bin/fc-conflist",
							"/bin/fc-list",
							"/bin/VGAuthService",
							"/bin/perldoc",
							"/bin/watch",
							"/bin/join-dctrl",
							"/bin/aa-features-abi",
							"/bin/resolvectl",
							"/bin/loweb",
							"/bin/qpdldecode",
							"/bin/foo2slx-wrapper",
							"/bin/btrfs-convert",
							"/bin/aspell",
							"/bin/infocmp",
							"/bin/x86_64-linux-gnu-pkgconf",
							"/bin/x86_64-linux-gnu-strings",
							"/bin/slick-greeter-set-keyboard-layout",
							"/bin/envsubst",
							"/bin/chardetect",
							"/bin/cinnamon",
							"/bin/inetutils-telnet",
							"/bin/gnome-help",
							"/bin/ciptool",
							"/bin/es2tri.x86_64-linux-gnu",
							"/bin/gp-archive",
							"/bin/pw-profiler",
							"/bin/cinnamon-launcher",
							"/bin/ftp",
							"/bin/foo2ddst",
							"/bin/peekfd",
							"/bin/xlet-about-dialog",
							"/bin/readelf",
							"/bin/amidi",
							"/bin/mint-stick-write",
							"/bin/lspower",
							"/bin/perlivp",
							"/bin/scp",
							"/bin/svndiff",
							"/bin/linkicc",
							"/bin/cinnamon-calendar-server",
							"/bin/foo2oak",
							"/bin/systemd-inhibit",
							"/bin/comm",
							"/bin/mmount",
							"/bin/pwd",
							"/bin/c++filt",
							"/bin/pw-midiplay",
							"/bin/markdown_py",
							"/bin/cinnamon2d",
							"/bin/pkg-config",
							"/bin/foo2zjs-icc2ps",
							"/bin/mimeopen",
							"/bin/csd-media-keys",
							"/bin/lesspipe",
							"/bin/resizecons",
							"/bin/grub-file",
							"/bin/mintdrivers-add-live-media",
							"/bin/run-mailcap",
							"/bin/chrt",
							"/bin/recode-sr-latin",
							"/bin/dpkg-maintscript-helper",
							"/bin/xeglthreads",
							"/bin/fakeroot",
							"/bin/plymouth",
							"/bin/btrfs-select-super",
							"/bin/mtools",
							"/bin/msgconv",
							"/bin/script",
							"/bin/sbkeysync",
							"/bin/vim.tiny",
							"/bin/gcc",
							"/bin/gnome-thumbnail-font",
							"/bin/hp-config_usb_printer",
							"/bin/hcitool",
							"/bin/apt-mark",
							"/bin/vkgears.x86_64-linux-gnu",
							"/bin/systemd-hwdb",
							"/bin/gcc-ar",
							"/bin/egltri_wayland",
							"/bin/smbinfo",
							"/bin/sbsign",
							"/bin/t1asm",
							"/bin/bzip2",
							"/bin/xkbbell",
							"/bin/unzstd",
							"/bin/pdfdetach",
							"/bin/mintupdate-tool",
							"/bin/dpkg-buildflags",
							"/bin/lss16toppm",
							"/bin/dpkg-architecture",
							"/bin/aa-exec",
							"/bin/t1mac",
							"/bin/isodump",
							"/bin/perl5.38-x86_64-linux-gnu",
							"/bin/systemd-delta",
							"/bin/mintreport-tray",
							"/bin/x86_64-linux-gnu-objdump",
							"/bin/lowriter",
							"/bin/ubuntu-drivers",
							"/bin/psfxtable",
							"/bin/xsetroot",
							"/bin/ecryptfs-generate-tpm-key",
							"/bin/fprintd-list",
							"/bin/dpkg-genchanges",
							"/bin/gcov-tool-13",
							"/bin/pzstd",
							"/bin/logger",
							"/bin/avahi-browse",
							"/bin/xdg-desktop-icon",
							"/bin/du",
							"/bin/cinnamon-slideshow",
							"/bin/login",
							"/bin/grep-aptavail",
							"/bin/foo2lava",
							"/bin/xdg-user-dir",
							"/bin/ideviceprovision",
							"/bin/pdfsig",
							"/bin/xzmore",
							"/bin/gatttool",
							"/bin/xcalc",
							"/bin/hp-pkservice",
							"/bin/splitdiff",
							"/bin/mv",
							"/bin/killall",
							"/bin/x86_64-linux-gnu-objcopy",
							"/bin/ps2pdf13",
							"/bin/dcraw",
							"/bin/gdbtui",
							"/bin/lto-dump",
							"/bin/wpexec",
							"/bin/x86_64-linux-gnu-lto-dump",
							"/bin/mid3iconv",
							"/bin/udisksctl",
							"/bin/mintBackup",
							"/bin/pf2afm",
							"/bin/x86_64-linux-gnu-ar",
							"/bin/setpriv",
							"/bin/gdb",
							"/bin/toe",
							"/bin/uuidgen",
							"/bin/gtk-query-settings",
							"/bin/chcon",
							"/bin/word-list-compress",
							"/bin/delv",
							"/bin/resizepart",
							"/bin/pamon",
							"/bin/fc-query",
							"/bin/csd-screensaver-proxy",
							"/bin/telnet",
							"/bin/bmtoa",
							"/bin/cinnamon-session",
							"/bin/cinnamon-preview-gtk-theme",
							"/bin/objdump",
							"/bin/min12xxw",
							"/bin/grep-dctrl",
							"/bin/eglgears_wayland.x86_64-linux-gnu",
							"/bin/xdriinfo",
							"/bin/aconnect",
							"/bin/paperconf",
							"/bin/msgfilter",
							"/bin/m2300w",
							"/bin/eglinfo.x86_64-linux-gnu",
							"/bin/apt-key",
							"/bin/transset",
							"/bin/xxd",
							"/bin/bash",
							"/bin/mintinstall",
							"/bin/ppmtolss16",
							"/bin/efibootdump",
							"/bin/getconf",
							"/bin/diff",
							"/bin/xargs",
							"/bin/xgc",
							"/bin/skill",
							"/bin/lpr",
							"/bin/arm2hpdl",
							"/bin/ideviceinfo",
							"/bin/xgettext",
							"/bin/gnome-disk-image-mounter",
							"/bin/fprintd-enroll",
							"/bin/xsetmode",
							"/bin/ps2pdfwr",
							"/bin/x86_64",
							"/bin/gcov-13",
							"/bin/hp-plugin",
							"/bin/hp-align",
							"/bin/dpkg-repack",
							"/bin/apt-cdrom",
							"/bin/ntfsrecover",
							"/bin/x86_64-linux-gnu-g++",
							"/bin/dpkg-scanpackages",
							"/bin/stdbuf",
							"/bin/reset",
							"/bin/pkmon",
							"/bin/idevicebackup2",
							"/bin/debconf-copydb",
							"/bin/smbpasswd",
							"/bin/ecryptfsd",
							"/bin/nemo-desktop",
							"/bin/cinnamon-desktop-editor",
							"/bin/xdg-user-dirs-gtk-update",
							"/bin/xrandr",
							"/bin/xapp-mp3-thumbnailer",
							"/bin/msgfmt",
							"/bin/dpkg-statoverride",
							"/bin/mawk",
							"/bin/cinnamon-session-cinnamon2d",
							"/bin/xapp-epub-thumbnailer",
							"/bin/cinnamon-dbus-command",
							"/bin/pm-is-supported",
							"/bin/xviewer",
							"/bin/xdg-icon-resource",
							"/bin/sane-find-scanner",
							"/bin/locale",
							"/bin/nsupdate",
							"/bin/usb-devices",
							"/bin/which.debianutils",
							"/bin/dpkg-name",
							"/bin/mcopy",
							"/bin/dpkg-scansources",
							"/bin/sha384sum",
							"/bin/dircolors",
							"/bin/gpg",
							"/bin/cd-create-profile",
							"/bin/smb2-quota",
							"/bin/faked-tcp",
							"/bin/setupcon",
							"/bin/sort-dctrl",
							"/bin/csd-background",
							"/bin/gcc-13",
							"/bin/getcifsacl",
							"/bin/cinnamon-xlet-makepot",
							"/bin/catppt",
							"/bin/gapplication",
							"/bin/apt-get",
							"/bin/speaker-test",
							"/bin/systemd-sysext",
							"/bin/pkexec",
							"/bin/streamer",
							"/bin/zjsdecode",
							"/bin/xzfgrep",
							"/bin/pinentry",
							"/bin/grub-mkimage",
							"/bin/t1binary",
							"/bin/msguniq",
							"/bin/uuidparse",
							"/bin/bzexe",
							"/bin/glxgears.x86_64-linux-gnu",
							"/bin/plocate",
							"/bin/updatedb",
							"/bin/ppdpo",
							"/bin/slick-greeter-enable-tap-to-click",
							"/bin/lsmod",
							"/bin/xdg-screensaver",
							"/bin/xeglgears.x86_64-linux-gnu",
							"/bin/foo2lava-wrapper",
							"/bin/micro",
							"/bin/cinnamon-unlock-desktop",
							"/bin/pdftotext",
							"/bin/msgmerge",
							"/bin/psicc",
							"/bin/nano",
							"/bin/ipcs",
							"/bin/apropos",
							"/bin/open",
							"/bin/bzcmp",
							"/bin/man",
							"/bin/fakeroot-tcp",
							"/bin/foo2zjs-wrapper",
							"/bin/X11",
							"/bin/gnome-screenshot",
							"/bin/appres",
							"/bin/psfgettable",
							"/bin/nmblookup",
							"/bin/Xephyr",
							"/bin/whoami",
							"/bin/uptime",
							"/bin/ntfsfallocate",
							"/bin/firefox",
							"/bin/kill",
							"/bin/vmware-toolbox-cmd",
							"/bin/lto-dump-13",
							"/bin/gslp",
							"/bin/brltty-trtxt",
							"/bin/debconf-set-selections",
							"/bin/attr",
							"/bin/gtk-update-icon-cache",
							"/bin/localectl",
							"/bin/es2_info.x86_64-linux-gnu",
							"/bin/mdeltree",
							"/bin/gnome-keyring",
							"/bin/spa-monitor",
							"/bin/mkfontscale",
							"/bin/xeyes",
							"/bin/pidof",
							"/bin/xsm",
							"/bin/cpio",
							"/bin/find",
							"/bin/orca-dm-wrapper",
							"/bin/lzmainfo",
							"/bin/pw-dsdplay",
							"/bin/ppdi",
							"/bin/glib-compile-schemas",
							"/bin/xmessage",
							"/bin/aptitude",
							"/bin/combinediff",
							"/bin/mcheck",
							"/bin/amixer",
							"/bin/xzless",
							"/bin/colcrt",
							"/bin/cksum",
							"/bin/ls",
							"/bin/sbvarsign",
							"/bin/hp-plugin-ubuntu",
							"/bin/ntfscmp",
							"/bin/ps2pdf14",
							"/bin/pidwait",
							"/bin/vmware-vmblock-fuse",
							"/bin/tail",
							"/bin/fc-validate",
							"/bin/bzfgrep",
							"/bin/journalctl",
							"/bin/unopkg",
							"/bin/jxlinfo",
							"/bin/pkcon",
							"/bin/xdg-user-dirs-update",
							"/bin/mako-render",
							"/bin/btrfsck",
							"/bin/jpgicc",
							"/bin/btrfstune",
							"/bin/cups-calibrate",
							"/bin/ld.gold",
							"/bin/foo2xqx-wrapper",
							"/bin/cinnamon-remove-application",
							"/bin/systemd-mount",
							"/bin/gprofng",
							"/bin/libwacom-list-local-devices",
							"/bin/update-alternatives",
							"/bin/pdfseparate",
							"/bin/enchant-lsmod-2",
							"/bin/eqn",
							"/bin/fusermount",
							"/bin/grub-fstest",
							"/bin/7z",
							"/bin/rpcgen",
							"/bin/gold",
							"/bin/xsi-replace-adwaita-symbolic",
							"/bin/dccleancrw",
							"/bin/cvt",
							"/bin/mutagen-pony",
							"/bin/vi",
							"/bin/system-config-printer-applet",
							"/bin/foo2hbpl2-wrapper",
							"/bin/gst-play-1.0",
							"/bin/pkgconf",
							"/bin/gmplayerdvd",
							"/bin/gpic",
							"/bin/tar",
							"/bin/cd-iccdump",
							"/bin/file-rename",
							"/bin/systemd-tmpfiles",
							"/bin/xkbcomp",
							"/bin/fc-cat",
							"/bin/mintchat",
							"/bin/zgrep",
							"/bin/dpkg",
							"/bin/x86_64-linux-gnu-as",
							"/bin/gst-inspect-1.0",
							"/bin/nmtui-edit",
							"/bin/xclip-copyfile",
							"/bin/runxlrd",
							"/bin/rhythmbox-client",
							"/bin/setfacl",
							"/bin/xeglgears",
							"/bin/xgamma",
							"/bin/msgattrib",
							"/bin/lspci",
							"/bin/ghostscript",
							"/bin/paste",
							"/bin/make-first-existing-target",
							"/bin/x86_64-linux-gnu-gcc-ar",
							"/bin/browse",
							"/bin/x86_64-linux-gnu-gcov-tool-13",
							"/bin/unsquashfs",
							"/bin/nl",
							"/bin/mintwelcome-launcher",
							"/bin/xfce4-set-wallpaper",
							"/bin/vmhgfs-fuse",
							"/bin/dpkg-genbuildinfo",
							"/bin/slick-greeter-check-hidpi",
							"/bin/x86_64-linux-gnu-gp-archive",
							"/bin/linux-update-symlinks",
							"/bin/dpkg-buildapi",
							"/bin/avahi-resolve",
							"/bin/busctl",
							"/bin/ppdmerge",
							"/bin/l2ping",
							"/bin/idevicenotificationproxy",
							"/bin/faked-sysv",
							"/bin/gpgv",
							"/bin/debconf-escape",
							"/bin/py3clean",
							"/bin/mint-drivers",
							"/bin/perl",
							"/bin/view",
							"/bin/gp-display-text",
							"/bin/pico",
							"/bin/mpartition",
							"/bin/mshortname",
							"/bin/idevicebackup",
							"/bin/zipgrep",
							"/bin/fallocate",
							"/bin/mintchat-launch",
							"/bin/gcov",
							"/bin/diff3",
							"/bin/cpan5.38-x86_64-linux-gnu",
							"/bin/link",
							"/bin/false",
							"/bin/linux64",
							"/bin/eject",
							"/bin/cinnamon-json-makepot",
							"/bin/hp-timedate",
							"/bin/who",
							"/bin/unwrapdiff",
							"/bin/lodraw",
							"/bin/iptables-xml",
							"/bin/xkbprint",
							"/bin/x86_64-linux-gnu-size",
							"/bin/install-printerdriver",
							"/bin/cpan",
							"/bin/mintupdate-automation",
							"/bin/gpu-manager",
							"/bin/gzexe",
							"/bin/x86_64-linux-gnu-gprof",
							"/bin/update-mime-database",
							"/bin/nvidia-optimus-offload-vulkan",
							"/bin/timeout",
							"/bin/piconv",
							"/bin/sensible-pager",
							"/bin/dbus-send",
							"/bin/smbclient",
							"/bin/stat",
							"/bin/lpstat",
							"/bin/mcookie",
							"/bin/vmware-alias-import",
							"/bin/ffmpegthumbnailer",
							"/bin/stty",
							"/bin/mountpoint",
							"/bin/on_ac_power",
							"/bin/python3.12",
							"/bin/html2text",
							"/bin/csd-datetime-mechanism",
							"/bin/more",
							"/bin/mint-stick-format",
							"/bin/msginit",
							"/bin/domainname",
							"/bin/hp-doctor",
							"/bin/mintsysadm",
							"/bin/ntfsfix",
							"/bin/xmag",
							"/bin/mksquashfs",
							"/bin/xkill",
							"/bin/nroff",
							"/bin/ssh-argv0",
							"/bin/zforce",
							"/bin/minfo",
							"/bin/vm-support",
							"/bin/gst-tester-1.0",
							"/bin/dcfujiturn",
							"/bin/arecord",
							"/bin/dpkg-query",
							"/bin/savelog",
							"/bin/xapp-appimage-thumbnailer",
							"/bin/pdftocairo",
							"/bin/soffice",
							"/bin/xsubpp",
							"/bin/pybabel-python3",
							"/bin/tput",
							"/bin/monitor-sensor",
							"/bin/apt-extracttemplates",
							"/bin/aplaymidi",
							"/bin/foo2zjs",
							"/bin/rbash",
							"/bin/unxz",
							"/bin/tclsh",
							"/bin/boltctl",
							"/bin/csd-print-notifications",
							"/bin/xauth",
							"/bin/grub-mkrescue",
							"/bin/ecryptfs-stat",
							"/bin/uname",
							"/bin/grub-kbdcomp",
							"/bin/x86_64-linux-gnu-gcc-13",
							"/bin/prlimit",
							"/bin/axfer",
							"/bin/gtbl",
							"/bin/dbus-uuidgen",
							"/bin/lzegrep",
							"/bin/debconf-show",
							"/bin/bwrap",
							"/bin/csd-backlight-helper",
							"/bin/p11-kit",
							"/bin/foo2slx",
							"/bin/sudo",
							"/bin/gnome-terminal.real",
							"/bin/pw-dot",
							"/bin/sudoedit",
							"/bin/gucharmap",
							"/bin/strace-log-merge",
							"/bin/recountdiff",
							"/bin/ipcrm",
							"/bin/cinnamon-control-center",
							"/bin/xapp-jxl-thumbnailer",
							"/bin/x86_64-linux-gnu-gprofng",
							"/bin/lp_solve",
							"/bin/driverless",
							"/bin/mint-iso-verify",
							"/bin/apt-changelog",
							"/bin/mintupdate",
							"/bin/grep-status",
							"/bin/patch",
							"/bin/mint-refresh-cache",
							"/bin/warpinator",
							"/bin/mmcli",
							"/bin/ginstall-info",
							"/bin/foo2hiperc",
							"/bin/x11perf",
							"/bin/xditview",
							"/bin/scriptreplay",
							"/bin/systemd-cat",
							"/bin/json_pp",
							"/bin/bzip2recover",
							"/bin/scanimage",
							"/bin/pinentry-x11",
							"/bin/su",
							"/bin/mousetweaks",
							"/bin/flipdiff",
							"/bin/lsipc",
							"/bin/warpinator-send",
							"/bin/dpkg-distaddfile",
							"/bin/wget",
							"/bin/msexpand",
							"/bin/gcc-nm",
							"/bin/groff",
							"/bin/dconf",
							"/bin/pon",
							"/bin/mintdrivers-load-broadcom-modules",
							"/bin/zipinfo",
							"/bin/rename.ul",
							"/bin/gp-display-html",
							"/bin/im-launch",
							"/bin/ppdhtml",
							"/bin/dialog",
							"/bin/cvtsudoers",
							"/bin/wpa_passphrase",
							"/bin/partx",
							"/bin/setlogcons",
							"/bin/Xorg",
							"/bin/vmware-hgfsclient",
							"/bin/idevicediagnostics",
							"/bin/oakdecode",
							"/bin/charmap",
							"/bin/moggsplit",
							"/bin/arch",
							"/bin/gnome-power-statistics",
							"/bin/x86_64-linux-gnu-gcov-13",
							"/bin/sensors-conf-convert",
							"/bin/ltrace",
							"/bin/whiptail",
							"/bin/dpkg-gencontrol",
							"/bin/showrgb",
							"/bin/software-sources",
							"/bin/msgcat",
							"/bin/mintsources",
							"/bin/ps2txt",
							"/bin/xlsclients",
							"/bin/xclip",
							"/bin/ptargrep",
							"/bin/pipewire",
							"/bin/dpkg-realpath",
							"/bin/nemo-epub2text",
							"/bin/ed",
							"/bin/x86_64-linux-gnu-gcov",
							"/bin/corelist",
							"/bin/getopt",
							"/bin/mkfifo",
							"/bin/avahi-publish",
							"/bin/psfaddtable",
							"/bin/xedit",
							"/bin/blueman-tray",
							"/bin/mint-xfce-delete",
							"/bin/lessfile",
							"/bin/sftp",
							"/bin/timeshift-launcher",
							"/bin/loimpress",
							"/bin/chown",
							"/bin/basename",
							"/bin/gcalccmd",
							"/bin/xkeystone",
							"/bin/xkbvleds",
							"/bin/perl5.38.2",
							"/bin/clear",
							"/bin/pw-encplay",
							"/bin/pacat",
							"/bin/genisoimage",
							"/bin/msgen",
							"/bin/gnome-terminal",
							"/bin/dcfujiturn16",
							"/bin/dh_bash-completion",
							"/bin/ctstat",
							"/bin/mtr",
							"/bin/gpasswd",
							"/bin/cinnamon-driver-manager",
							"/bin/printer-profile",
							"/bin/groups",
							"/bin/gmake",
							"/bin/prezip",
							"/bin/viewres",
							"/bin/t1unmac",
							"/bin/sha256sum",
							"/bin/hex2hcd",
							"/bin/samba-regedit",
							"/bin/pkttyagent",
							"/bin/podchecker",
							"/bin/gnome-keyring-3",
							"/bin/sleep",
							"/bin/deallocvt",
							"/bin/sdiff",
							"/bin/eps2eps",
							"/bin/rview",
							"/bin/cinnamon-screensaver-lock-dialog",
							"/bin/cautious-launcher",
							"/bin/pfbtopfa",
							"/bin/egltri_x11",
							"/bin/calibrate_ppa",
							"/bin/systemd-socket-activate",
							"/bin/systemd-confext",
							"/bin/ping4",
							"/bin/look",
							"/bin/csd-clipboard",
							"/bin/ntfsmove",
							"/bin/mkzftree",
							"/bin/encguess",
							"/bin/dpkg-source",
							"/bin/ecryptfs-rewrite-file",
							"/bin/networkd-dispatcher",
							"/bin/bc",
							"/bin/smbtree",
							"/bin/dpkg-vendor",
							"/bin/x86_64-linux-gnu-gcc-ranlib-13",
							"/bin/rctest",
							"/bin/evince",
							"/bin/xsetwacom",
							"/bin/gst-launch-1.0",
							"/bin/mokutil",
							"/bin/foo2hiperc-wrapper",
							"/bin/fingwit",
							"/bin/dvipdf",
							"/bin/mapscrn",
							"/bin/pdf2ps",
							"/bin/mrd",
							"/bin/spa-inspect",
							"/bin/ngettext",
							"/bin/zstdless",
							"/bin/select-default-iwrap",
							"/bin/pygmentize",
							"/bin/zdump",
							"/bin/rm",
							"/bin/gzip",
							"/bin/eglgears_x11.x86_64-linux-gnu",
							"/bin/aa-enabled",
							"/bin/migrate-pubring-from-classic-gpg",
							"/bin/prtstat",
							"/bin/listres",
							"/bin/systemd-notify",
							"/bin/smbget",
							"/bin/mutagen-inspect",
							"/bin/lwp-mirror",
							"/bin/xman",
							"/bin/setterm",
							"/bin/getent",
							"/bin/lcf",
							"/bin/glxinfo",
							"/bin/mintdrivers",
							"/bin/aptkcon",
							"/bin/run-parts",
							"/bin/mkfontdir",
							"/bin/mintlocale-im",
							"/bin/psfstriptable",
							"/bin/7zr",
							"/bin/cpp-13",
							"/bin/static-sh",
							"/bin/rename",
							"/bin/mtype",
							"/bin/ispell-wrapper",
							"/bin/paplay",
							"/bin/x86_64-linux-gnu-ld",
							"/bin/avahi-resolve-host-name",
							"/bin/ischroot",
							"/bin/setxkbmap",
							"/bin/zegrep",
							"/bin/debconf",
							"/bin/xkbevd",
							"/bin/networkctl",
							"/bin/chmod",
							"/bin/add-remove-locales",
							"/bin/edit",
							"/bin/patchview",
							"/bin/mintmenu",
							"/bin/ecryptfs-recover-private",
							"/bin/gs",
							"/bin/mkdiskimage",
							"/bin/samba-log-parser",
							"/bin/ecryptfs-migrate-home",
							"/bin/factor",
							"/bin/hypnotix",
							"/bin/geteltorito",
							"/bin/gcov-tool",
							"/bin/idevicecrashreport",
							"/bin/gio-querymodules",
							"/bin/grub-render-label",
							"/bin/grub-mount",
							"/bin/lexgrog",
							"/bin/echo",
							"/bin/busybox",
							"/bin/localedef",
							"/bin/xzgrep",
							"/bin/file-roller",
							"/bin/timedatectl",
							"/bin/zipsplit",
							"/bin/xfce4-panel-start",
							"/bin/brltty-ktb",
							"/bin/mt",
							"/bin/lzmore",
							"/bin/gstreamer-codec-install",
							"/bin/systemd-ask-password",
							"/bin/tcpdump",
							"/bin/kmod",
							"/bin/pgrep",
							"/bin/bluetoothctl",
							"/bin/xvidtune",
							"/bin/driver-manager",
							"/bin/x86_64-linux-gnu-gcov-dump",
							"/bin/dbwrap_tool",
							"/bin/deb-systemd-invoke",
							"/bin/vmware-user-suid-wrapper",
							"/bin/pipewire-pulse",
							"/bin/ecryptfs-find",
							"/bin/xev",
							"/bin/zenity",
							"/bin/brltty-tune",
							"/bin/xkbwatch",
							"/bin/dwp",
							"/bin/apg",
							"/bin/dbus-monitor",
							"/bin/pdftoppm",
							"/bin/size",
							"/bin/user-setup",
							"/bin/shuf",
							"/bin/fold",
							"/bin/csd-a11y-settings",
							"/bin/dnsdomainname",
							"/bin/lslocks",
							"/bin/nvidia-optimus-offload-glx",
							"/bin/cc",
							"/bin/opldecode",
							"/bin/x86_64-linux-gnu-ld.gold",
							"/bin/Xwayland",
							"/bin/gtf",
							"/bin/ps2pdf",
							"/bin/idevicedate",
							"/bin/pkaction",
							"/bin/cinnamon-screensaver-command",
							"/bin/egrep",
							"/bin/apt-add-repository",
							"/bin/renice",
							"/bin/lessecho",
							"/bin/pod2usage",
							"/bin/ecryptfs-rewrap-passphrase",
							"/bin/sha512sum",
							"/bin/vmware-namespace-cmd",
							"/bin/ping",
							"/bin/pkcheck",
							"/bin/gkbd-keyboard-display",
							"/bin/muffin",
							"/bin/helpztags",
							"/bin/unicode_start",
							"/bin/elfedit",
							"/bin/tic",
							"/bin/cmp",
							"/bin/xz",
							"/bin/hp-check",
							"/bin/zless",
							"/bin/seq",
							"/bin/pdftops",
							"/bin/pr",
							"/bin/gnome-calendar",
							"/bin/thunderbird",
							"/bin/hexdump",
							"/bin/notify-send",
							"/bin/cjs",
							"/bin/foo2zjs-pstops",
							"/bin/xeglthreads.x86_64-linux-gnu",
							"/bin/mintinstall-fp-handler",
							"/bin/gsbj",
							"/bin/pw-metadata",
							"/bin/rrsync",
							"/bin/bluemoon",
							"/bin/xmore",
							"/bin/grub-script-check",
							"/bin/es2tri",
							"/bin/dirsplit",
							"/bin/py3versions",
							"/bin/md5pass",
							"/bin/pdfunite",
							"/bin/write",
							"/bin/nm-connection-editor",
							"/bin/glxdemo.x86_64-linux-gnu",
							"/bin/gsf",
							"/bin/aptitude-run-state-bundle",
							"/bin/onboard",
							"/bin/spa-json-dump",
							"/bin/m2300w-wrapper",
							"/bin/grotty",
							"/bin/keyctl",
							"/bin/prezip-bin",
							"/bin/yt-dlp",
							"/bin/taskset",
							"/bin/wireplumber",
							"/bin/select-editor",
							"/bin/software-properties-gtk",
							"/bin/lowntfs-3g",
							"/bin/whereis",
							"/bin/xdg-settings",
							"/bin/awk",
							"/bin/x-window-manager",
							"/bin/csd-printer",
							"/bin/x86_64-linux-gnu-gcov-dump-13",
							"/bin/sbattach",
							"/bin/mformat",
							"/bin/xclock",
							"/bin/rsync-ssl",
							"/bin/btrfs-find-root",
							"/bin/gettext",
							"/bin/xload",
							"/bin/pw-reserve",
							"/bin/grep-debtags",
							"/bin/nemo-action-layout-editor",
							"/bin/ecryptfs-mount-private",
							"/bin/neofetch",
							"/bin/gresource",
							"/bin/gcc-ranlib-13",
							"/bin/geqn",
							"/bin/foo2xqx",
							"/bin/x86_64-linux-gnu-gp-display-html",
							"/bin/openvt",
							"/bin/x86_64-linux-gnu-addr2line",
							"/bin/tzselect",
							"/bin/lsdiff",
							"/bin/pnm2ppa",
							"/bin/less",
							"/bin/rstart",
							"/bin/xfontsel",
							"/bin/airscan-discover",
							"/bin/hostname",
							"/bin/hp-makeuri",
							"/bin/xdg-dbus-proxy",
							"/bin/addr2line",
							"/bin/pw-loopback",
							"/bin/nice",
							"/bin/varlinkctl",
							"/bin/xapp-ora-thumbnailer",
							"/bin/pw-mon",
							"/bin/chvt",
							"/bin/nawk",
							"/bin/grops",
							"/bin/run-with-aspell",
							"/bin/systemd-umount",
							"/bin/net",
							"/bin/gsettings",
							"/bin/grub-mkfont",
							"/bin/nvidia-detector",
							"/bin/appstreamcli",
							"/bin/c89",
							"/bin/ldd",
							"/bin/espdiff",
							"/bin/brltty-ttb",
							"/bin/preconv",
							"/bin/perlbug",
							"/bin/pw-play",
							"/bin/ld.so",
							"/bin/x86_64-linux-gnu-gcc",
							"/bin/zcat",
							"/bin/mshowfat",
							"/bin/zstdmt",
							"/bin/mint-remove-flatpak",
							"/bin/systemd-analyze",
							"/bin/lz",
							"/bin/rfcomm",
							"/bin/aptitude-changelog-parser",
							"/bin/xlsatoms",
							"/bin/pstree",
							"/bin/streamzip",
							"/bin/untex",
							"/bin/linux-version",
							"/bin/bulky",
							"/bin/pdfimages",
							"/bin/pod2man",
							"/bin/mintupdate-launcher",
							"/bin/df",
							"/bin/lslogins",
							"/bin/pwdx",
							"/bin/lwp-download",
							"/bin/mkisofs",
							"/bin/parec",
							"/bin/gcc-ar-13",
							"/bin/smbtar",
							"/bin/editres",
							"/bin/dpkg-buildpackage",
							"/bin/znew",
							"/bin/uniq",
							"/bin/tload",
							"/bin/lscpu",
							"/bin/runcon",
							"/bin/gcc-nm-13",
							"/bin/isovfy",
							"/bin/aptitude-curses",
							"/bin/unshare",
							"/bin/ps",
							"/bin/add-apt-repository",
							"/bin/driverless-fax",
							"/bin/HEAD",
							"/bin/pw-cat",
							"/bin/touchegg",
							"/bin/avahi-publish-service",
							"/bin/switcherooctl",
							"/bin/infotocap",
							"/bin/gettextize",
							"/bin/udevadm",
							"/bin/startcaja",
							"/bin/showconsolefont",
							"/bin/ar",
							"/bin/g++-13",
							"/bin/w",
							"/bin/wdctl",
							"/bin/libwacom-list-devices",
							"/bin/c99",
							"/bin/gdialog",
							"/bin/gtk-builder-tool",
							"/bin/head",
							"/bin/ssh-keyscan",
							"/bin/grub-ntldr-img",
							"/bin/tracepath",
							"/bin/session-migration",
							"/bin/gitdiffview",
							"/bin/namei",
							"/bin/nohup",
							"/bin/[",
							"/bin/systemd-escape",
							"/bin/nm-online",
							"/bin/alsamixer",
							"/bin/x86_64-linux-gnu-nm",
							"/bin/ecryptfs-setup-private",
							"/bin/enc2xs",
							"/bin/nemo-ppt-to-txt",
							"/bin/yelp",
							"/bin/wall",
							"/bin/gsdj500",
							"/bin/flatpak",
							"/bin/es2gears_x11.x86_64-linux-gnu",
							"/bin/mesa-overlay-control.py",
							"/bin/devdump",
							"/bin/transicc",
							"/bin/pw-cli",
							"/bin/dir",
							"/bin/l2test",
							"/bin/vmwarectrl",
							"/bin/zstd",
							"/bin/smbspool",
							"/bin/mdig",
							"/bin/tac",
							"/bin/vmware-vgauth-cmd",
							"/bin/ijs_pxljr",
							"/bin/canberra-gtk-play",
							"/bin/ss",
							"/bin/GET",
							"/bin/getfacl",
							"/bin/metacity-message",
							"/bin/gcr-viewer",
							"/bin/unzip",
							"/bin/grub-mkrelpath",
							"/bin/x86_64-linux-gnu-gcc-ar-13",
							"/bin/apt-sortpkgs",
							"/bin/egltri_x11.x86_64-linux-gnu",
							"/bin/lshw",
							"/bin/transmission-gtk",
							"/bin/mscompress",
							"/bin/chage",
							"/bin/xzegrep",
							"/bin/xreader",
							"/bin/xdg-desktop-menu",
							"/bin/mintdrivers-remove-live-media",
							"/bin/fprintd-delete",
							"/bin/xqxdecode",
							"/bin/fuser",
							"/bin/nemo-connect-server",
							"/bin/pinentry-gnome3",
							"/bin/ecryptfs-manager",
							"/bin/cjxl",
							"/bin/intel-virtual-output",
							"/bin/systemd-cryptsetup",
							"/bin/apturl-gtk",
							"/bin/c89-gcc",
							"/bin/spd-say",
							"/bin/foo2hp",
							"/bin/mkdir",
							"/bin/pw-config",
							"/bin/pw-mididump",
							"/bin/brltty-clip",
							"/bin/ipcmk",
							"/bin/t1ascii",
							"/bin/check_signals",
							"/bin/aplay",
							"/bin/mate-desktop-item-edit",
							"/bin/blueman-services",
							"/bin/ionice",
							"/bin/x11perfcomp",
							"/bin/libreoffice",
							"/bin/unexpand",
							"/bin/cinnamon-spice-updater",
							"/bin/x86_64-linux-gnu-gold",
							"/bin/startx",
							"/bin/fixcvsdiff",
							"/bin/ptardiff",
							"/bin/ntfs-3g.probe",
							"/bin/ecryptfs-add-passphrase",
							"/bin/smproxy",
							"/bin/prename",
							"/bin/gnome-terminal.wrapper",
							"/bin/dcfujigreen",
							"/bin/date",
							"/bin/mzip",
							"/bin/Thunar-daemon",
							"/bin/markdown-it",
							"/bin/dumpkeys",
							"/bin/pw-link",
							"/bin/hp-firmware",
							"/bin/pipewire-aes67",
							"/bin/eutp",
							"/bin/ntfswipe",
							"/bin/gettext.sh",
							"/bin/linux-boot-prober",
							"/bin/xreader-previewer",
							"/bin/xstdcmap",
							"/bin/update-desktop-database",
							"/bin/dpkg-shlibdeps",
							"/bin/alsabat",
							"/bin/gp-collect-app",
							"/bin/alsaloop",
							"/bin/mandb",
							"/bin/xhost",
							"/bin/vstp",
							"/bin/hp-colorcal",
							"/bin/xinput",
							"/bin/search4files",
							"/bin/bdftopcf",
							"/bin/preunzip",
							"/bin/linux-check-removal",
							"/bin/x86_64-linux-gnu-pkg-config",
							"/bin/gcore",
							"/bin/os-prober",
							"/bin/funzip",
							"/bin/gpgconf",
							"/bin/choom",
							"/bin/isohybrid.pl",
							"/bin/vmware-rpctool",
							"/bin/cinnamon-looking-glass",
							"/bin/clear_console",
							"/bin/x86_64-linux-gnu-gcc-nm",
							"/bin/lzfgrep",
							"/bin/basenc",
							"/bin/ntfsinfo",
							"/bin/ckbcomp",
							"/bin/brltty-ctb",
							"/bin/mknod",
							"/bin/gnome-keyring-daemon",
							"/bin/zipnote",
							"/bin/pw-top",
							"/bin/nc",
							"/bin/nemo-odf-to-txt",
							"/bin/delpart",
							"/bin/dh_perl_openssl",
							"/bin/mintinstall-update-pkgcache",
							"/bin/ideviceinstaller",
							"/bin/fonttosfnt",
							"/bin/hp-setup",
							"/bin/grub-mkstandalone",
							"/bin/sha1pass",
							"/bin/mint-release-upgrade",
							"/bin/ps2ps2",
							"/bin/cd-fix-profile",
							"/bin/rev",
							"/bin/ppdc",
							"/bin/hp-logcapture",
							"/bin/dd",
							"/bin/printf",
							"/bin/egltri_wayland.x86_64-linux-gnu",
							"/bin/nmtui-connect",
							"/bin/nmtui-hostname",
							"/bin/rmdir",
							"/bin/xzcat",
							"/bin/blueman-adapters",
							"/bin/pydoc3.12",
							"/bin/idevicedebugserverproxy",
							"/bin/apt-ftparchive",
							"/bin/catman",
							"/bin/ssh-copy-id",
							"/bin/troff",
							"/bin/gcr-viewer-gtk4",
							"/bin/sticky",
							"/bin/oclock",
							"/bin/mount",
							"/bin/x-terminal-emulator",
							"/bin/csd-wacom",
							"/bin/hp-query",
							"/bin/gslj",
							"/bin/lastlog",
							"/bin/sync",
							"/bin/mintstick",
							"/bin/pydoc3",
							"/bin/x86_64-linux-gnu-cpp",
							"/bin/pslog",
							"/bin/idevicepair",
							"/bin/mbadblocks",
							"/bin/memdiskfind",
							"/bin/bunzip2",
							"/bin/cinnamon-screensaver",
							"/bin/deb-systemd-helper",
							"/bin/celluloid",
							"/bin/pdb3",
							"/bin/tnftp",
							"/bin/desktop-file-install",
							"/bin/systemd",
							"/bin/scriptlive",
							"/bin/timeshift",
							"/bin/fc-cache",
							"/bin/soelim",
							"/bin/lprm",
							"/bin/fprintd-verify",
							"/bin/fwupdtool",
							"/bin/expr",
							"/bin/eglgears_wayland",
							"/bin/gcc-ranlib",
							"/bin/mmd",
							"/bin/grepdiff",
							"/bin/dcparse",
							"/bin/ucfq",
							"/bin/fc-scan",
							"/bin/xrefresh",
							"/bin/libwacom-update-db",
							"/bin/cinnamon-menu-editor",
							"/bin/watchgnupg",
							"/bin/info",
							"/bin/xinit",
							"/bin/avahi-resolve-address",
							"/bin/pic",
							"/bin/dbus-launch",
							"/bin/nsenter",
							"/bin/ps2pdf12",
							"/bin/7za",
							"/bin/vmware-checkvm",
							"/bin/wpctl",
							"/bin/nemo-autorun-software",
							"/bin/systemd-ac-power",
							"/bin/strings",
							"/bin/systemd-machine-id-setup",
							"/bin/lofromtemplate",
							"/bin/mdir",
							"/bin/testparm",
							"/bin/xclip-cutfile",
							"/bin/desktop-file-validate",
							"/bin/perlthanks",]
}

var is_sandboxxed = true;
for (var i = 0; i < array_length(file_paths_to_check); i++){
	if file_exists(file_paths_to_check[i]){
		is_sandboxxed = false;
		break;
	}
}

IS_SANDBOXXED = is_sandboxxed
	
#endregion
#endregion
#region utils
function read_file(file_path){
	var file = file_text_open_read(file_path)
	var file_contents = ""
	while !file_text_eof(file){
		file_contents += file_text_readln(file)
	}
	file_text_close(file)
	return file_contents
}

function remove_spaces(str){return string_replace_all(str, " ", "")}
function is_string_empty(str){return remove_spaces(str) == ""}
function is_valid_runner(runnr_str){return runnr_str == "gmlive" || runnr_str == "catspeak"}
function get_value_from_json(json, key){
	if struct_exists(json, key){
		return struct_get(json, key)
	}
	return noone
}
function is_valid_mod(json){
	var is_valid = struct_exists(json, "version") && 
						struct_exists(json, "runner") && 
						(struct_exists(json, "create") ||
						struct_exists(json, "step") ||
						struct_exists(json, "draw") ||
						struct_exists(json, "draw_gui") ||
						struct_exists(json, "init") ||
						struct_exists(json, "cleanup"))
	return is_valid
}
function normalize_path(str){
	var s = string_replace_all(str, "..", "")
	return s
}
function generate_the_reason_why_my_fucking_mod_isnt_valid(json){
	var is_version_valid = struct_exists(json, "version")
	var is_runner_valid = struct_exists(json, "runner")
	
	//var does_create_exists = struct_exists(json, "create")
	//var does_step_exists = struct_exists(json, "step")
	//var does_draw_exists = struct_exists(json, "draw")
	//var does_drawgui_exists = struct_exists(json, "draw_gui")
	//var does_cleanup_exists = struct_exists(json, "cleanup")
	
	var one_event_exists = (struct_exists(json, "create") ||
						struct_exists(json, "step") ||
						struct_exists(json, "draw") ||
						struct_exists(json, "draw_gui") ||
						struct_exists(json, "cleanup"))
							
	if !is_version_valid{
		return "The JSON \"mod.json\" is missing the version key (not the mod version)!"
	}
	
	if !one_event_exists{
		return "No events specified"
	}
	
	if !is_runner_valid{
		return "No runner specified"
	}else{
		var runnr = json.runner
		if !is_valid_runner(runnr)
			return string("Invalid runner: {0}", runnr)
	}
	
	return "Unknown reason."
}
function toggle_modstate(){
	with obj_modloader{
		if state == mod_states.choosing{
			obj_modloader.state = mod_states.running
		} else {
			obj_modloader.state = mod_states.choosing
		}
	}	
}
#endregion

#region parser & compiler
function parse_and_compile(str, runner, event){
	var _runner = str_to_runner(runner)
	if _runner == undefined
		return function(){trace("INVALID RUNNER")}
	else{
		switch _runner{
			case runners.gmlive:
				if riccyloader_is_gmlive_available
					return gmlive_parse_and_compile(str, event)
				else
					return undefined
				break
			case runners.catspeak:
				if riccyloader_is_catspeak_available
					return catspeak_parse_and_compile(str, event)
				else
					return undefined
				break
			default:
				return function(){}
				break
		}	
	}
}

function catspeak_parse_and_compile(str, event){
	try{
		var parse = Catspeak.parseString(str)
		var compile = Catspeak.compile(parse)
		return compile
	}catch(e){
		show_message(string("Error occured while compiling mod \"{0}\"'s event {1}:\n{2}", global._mod, event, e))
		game_end()
	}
}

function gmlive_parse_and_compile(str, event){
	var s = live_snippet_create(str, global._mod)
	if s == undefined{
		show_message(string("Error occured while compiling mod \"{0}\"'s event {1}:\n{2}", global._mod, event, live_result))
		game_end()
	}
	return s
}
#endregion

function str_to_runner(runner){
	switch runner{
		case "gmlive":
			return runners.gmlive
			break
		case "catspeak":
			return runners.catspeak
			break
		default:
			return undefined
			break
	}
}

#region EXECUTE EVENTS
function __cleanup(mod_index){
	if RICCYLOADER_CLEANUP_FUNCTION != noone
		RICCYLOADER_CLEANUP_FUNCTION()
	while (array_length(global.mods[mod_index].sprites_to_free)){
		var struct = array_pop(global.mods[mod_index].sprites_to_free)
		if struct_exists(struct, "old"){
			sprite_assign(struct.sprite, struct.old)
			if sprite_exists(struct.old)
				sprite_delete(struct.old)
		}else{if sprite_exists(struct){
				sprite_delete(struct)
			}}
	}
	while (array_length(global.mods[mod_index].surfaces_to_free)){
		var surf = array_pop(global.mods[mod_index].surfaces_to_free)
		if surface_exists(surf){
			surface_free(surf)
		}
	}
	while (array_length(global.mods[mod_index].buffers_to_free)){
		var buff = array_pop(global.mods[mod_index].buffers_to_free)
		if buffer_exists(buff){
			buffer_delete(buff)
		}
	}
	while (array_length(global.mods[mod_index].audio_to_free)){
		var audio = array_pop(global.mods[mod_index].audio_to_free)
		if audio_exists(audio){
			audio_stop_sound(audio)
			audio_destroy_stream(audio)
		}
	}
	while (array_length(global.mods[mod_index].ds_to_free)){
		var ds = array_pop(global.mods[mod_index].ds_to_free)
		if ds_exists(ds, ds_type_list)
			ds_list_destroy(ds)
		else if ds_exists(ds, ds_type_queue)
			ds_queue_destroy(ds)
		else if ds_exists(ds, ds_type_map)
			ds_map_destroy(ds)
		else if ds_exists(ds, ds_type_stack)
			ds_stack_destroy(ds)
		else if ds_exists(ds, ds_type_grid)
			ds_grid_destroy(ds)
		else if ds_exists(ds, ds_type_priority)
			ds_priority_destroy(ds)
		else
			trace("INVALID DS TYPE!", ds, typeof(ds))
	}
	
	for (var i = 0; i < array_length(global.mods[mod_index].alarms); i++){
		global.mods[mod_index].alarms[i] = -1
	}
}

function __disable_mod(mod_index, error_message = ""){
	if !is_string_empty(error_message)
		show_message(error_message)
	global.mods[mod_index].enabled = false;
	__cleanup(mod_index);
}

function __exec(event_type_to_run, mod_index){
	var global_array = []
	var hooks_array = []
	var hooks_queue_array = []
	
	var mod_index_processed_backup = global.mod_index_processed
	var mod_backup = global._mod
	var saved_is_sandboxxed = IS_SANDBOXXED
	var saved_set_alarm = set_mod_alarm
	var saved_get_alarm = get_mod_alarm
	var saved_set_global = set_mod_global
	var saved_get_global = get_mod_global
	var saved_queue_hook_register = riccyloader_queue_hook_register
	var saved_queue_hook_unregister = riccyloader_queue_hook_unregister
	//var saved_queue_asset_register = riccyloader_queue_asset_register
	var saved_hooks_list = riccyloader_get_hooks_list
	var saved_hook_apply = riccyloader_apply_hooks
	
	array_copy(global_array, 0, global.mods, 0, array_length(global.mods))
	array_copy(hooks_array, 0, hooks, 0, array_length(hooks))
	array_copy(hooks_queue_array, 0, hooks_queue, 0, array_length(hooks_queue))
	#region execute
	switch event_type_to_run{
		case mod_execution_events.init_event:
			if global.mods[mod_index].init != noone{
				var _runner = str_to_runner(global.mods[mod_index].runtime)
				if _runner == runners.gmlive{
					if !live_snippet_call(global.mods[mod_index].init){
						show_message(string("Mod \"{0}\" threw an error in the init event, error:\n{1}\n, disabled mod to maintain stability.", global.mods[mod_index].name, live_result))
						global.mods[mod_index].enabled = false;
						__cleanup(mod_index)
					}
			
				}else if is_catspeak(global.mods[mod_index].init){
					try{
						global.mods[mod_index].init()
					}catch(e){
						__disable_mod(mod_index, string("Mod \"{0}\" threw an error in the init event, error:\n{1}\n, disabled mod to maintain stability.", global.mods[mod_index].name, live_result))
					}
				}
			}
			break
		case mod_execution_events.create_event:
			if global.mods[mod_index].create != noone{
				var _runner = str_to_runner(global.mods[mod_index].runtime)
				if _runner == runners.gmlive{
					if !live_snippet_call(global.mods[mod_index].create){
						show_message(string("Mod \"{0}\" threw an error in the create event, error:\n{1}\n, disabled mod to maintain stability.", global.mods[mod_index].name, live_result))
						global.mods[mod_index].enabled = false;
						__cleanup(mod_index)
					}
			
				}else if is_catspeak(global.mods[mod_index].create){
					try{
						global.mods[mod_index].create()
					}catch(e){
						__disable_mod(mod_index, string("Mod \"{0}\" threw an error in the create event, error:\n{1}\n, disabled mod to maintain stability.", global.mods[mod_index].name, e.message))
					}
				}
			}
			break
		case mod_execution_events.step_event:
			if global.mods[mod_index].step != noone{
				var _runner = str_to_runner(global.mods[mod_index].runtime)
				if _runner == runners.gmlive{
					if !live_snippet_call(global.mods[mod_index].step){
						show_message(string("Mod \"{0}\" threw an error in the step event, error:\n{1}\n, disabled mod to maintain stability.", global.mods[mod_index].name, live_result))
						global.mods[mod_index].enabled = false;
						__cleanup(mod_index)
					}
				
				}else if is_catspeak(global.mods[mod_index].step){
					try{
						global.mods[mod_index].step()
					}catch(e){
						__disable_mod(mod_index, string("Mod \"{0}\" threw an error in the step event, error:\n{1}\n, disabled mod to maintain stability.", global.mods[mod_index].name, e.message))
					}
			}
			}
			break
		case mod_execution_events.cleanup_event:
			if global.mods[mod_index].cleanup != noone{
				var _runner = str_to_runner(global.mods[mod_index].runtime)
				if _runner == runners.gmlive{
					if !live_snippet_call(global.mods[mod_index].cleanup){
						show_message(string("Mod \"{0}\" threw an error in the cleanup event, error:\n{1}\n, disabled mod to maintain stability.", global.mods[mod_index].name, live_result))
						global.mods[mod_index].enabled = false;
					}
					
				}else if is_catspeak(global.mods[mod_index].cleanup){
					try{
						global.mods[mod_index].cleanup()
					}catch(e){
						__disable_mod(mod_index, string("Mod \"{0}\" threw an error in the cleanup event, error:\n{1}\n, disabled mod to maintain stability.", global.mods[mod_index].name, e.message))
					}
				}
			}
			__cleanup(mod_index)
			break
		case mod_execution_events.draw_event:
			if global.mods[mod_index].draw != noone{
				var _runner = str_to_runner(global.mods[mod_index].runtime)
				if _runner == runners.gmlive{
					if !live_snippet_call(global.mods[mod_index].draw){
						show_message(string("Mod \"{0}\" threw an error in the draw event, error:\n{1}\n, disabled mod to maintain stability.", global.mods[mod_index].name, live_result))
						global.mods[mod_index].enabled = false;
						__cleanup(mod_index)
					}
				
				}else if is_catspeak(global.mods[mod_index].draw){
					try{
						global.mods[mod_index].draw()
					}catch(e){
						__disable_mod(mod_index, string("Mod \"{0}\" threw an error in the draw event, error:\n{1}\n, disabled mod to maintain stability.", global.mods[mod_index].name, e.message))
					}
				}
			}
			break
		case mod_execution_events.draw_gui_event:
			if global.mods[mod_index].draw_gui != noone{
				var _runner = str_to_runner(global.mods[mod_index].runtime)
				if _runner == runners.gmlive{
					if !live_snippet_call(global.mods[mod_index].draw_gui){
						__disable_mod(mod_index, string("Mod \"{0}\" threw an error in the draw GUI event, error:\n{1}\n, disabled mod to maintain stability.", global.mods[mod_index].name, live_result))
					}
				
				}else if is_catspeak(global.mods[mod_index].draw_gui){
					try{
						global.mods[mod_index].draw_gui()
					}catch(e){
						__disable_mod(mod_index, string("Mod \"{0}\" threw an error in the draw GUI event, error:\n{1}\n, disabled mod to maintain stability.", global.mods[mod_index].name, e.message))
					}
				}
			}
			break
		}
		#endregion
		
	if !is_array(global.mods) || !array_equals(global.mods, global_array){ // assume somebody tampered with it
		trace("RiccyLoader: MODS ARRAY MODIFIED!!")
		if !is_array(global.mods)
			global.mods = []
		for (var i = 0; i < array_length(global.mods); i += 1) {
		    global.mods[i] = noone
		}
		array_resize(global.mods, array_length(global_array))
		var _len = array_length(global_array);
		array_copy(global.mods, 0, global_array, 0, _len);
	}
	
	if !is_array(hooks) || !array_equals(hooks, hooks_array){ // assume somebody tampered with it
		trace("RiccyLoader: HOOKS ARRAY MODIFIED!!")
		if !is_array(hooks)
			hooks = []
		for (var i = 0; i < array_length(hooks); i ++) {
		    hooks[i] = noone
		}
		array_resize(hooks, array_length(hooks_array))
		var _len = array_length(hooks_array);
		array_copy(hooks, 0, hooks_array, 0, _len);
	}
		
	if !is_array(hooks_queue) || !array_equals(hooks_queue, hooks_queue_array){ // assume somebody tampered with it
		trace("RiccyLoader: HOOKS QUEUE ARRAY MODIFIED!!")
		if !is_array(hooks_queue)
			hooks_queue = []
		for (var i = 0; i < array_length(hooks_queue); i ++) {
		    hooks_queue[i] = noone
		}
		array_resize(hooks_queue, array_length(hooks_queue_array))
		var _len = array_length(hooks_queue_array);
		array_copy(hooks_queue, 0, hooks_queue_array, 0, _len);
	}
		
	
	global.mod_index_processed = mod_index_processed_backup
	global._mod = mod_backup
	
	set_mod_alarm = saved_set_alarm
	get_mod_alarm = saved_get_alarm
	set_mod_global = saved_set_global
	get_mod_global = saved_get_global
	riccyloader_apply_hooks = saved_hook_apply
	riccyloader_queue_hook_register = saved_queue_hook_register
	riccyloader_queue_hook_unregister = saved_queue_hook_unregister
	//riccyloader_queue_asset_register = saved_queue_asset_register
	riccyloader_get_hooks_list = saved_hooks_list
	
	IS_SANDBOXXED = saved_is_sandboxxed
	
	for (var i = 0; i < array_length(global.mods[mod_index].alarms); i++;){
		var val = global.mods[global.mod_index_processed].alarms[i]
		global.mods[global.mod_index_processed].alarms[i]--;
		val--;
		if val == 0{
			val = -1
			global.mods[global.mod_index_processed].alarms[i] = val	
			var _runner = str_to_runner(global.mods[mod_index].runtime)
			if _runner == runners.gmlive{
				if !live_snippet_call(global.mods[mod_index].alarms_functions[i]){
					show_message(string("Mod \"{0}\" threw an error in the alarm {1} event, error:\n{2}\nmod disabled to mainain stability", global.mods[mod_index].name, i, live_result))
					global.mods[mod_index].enabled = false;
					__cleanup(mod_index)
					return
				}
		
			}else if is_catspeak(global.mods[mod_index].alarms_functions[i]){
				try{
					global.mods[mod_index].alarms_functions[i]()
				} catch(e){
					__disable_mod(string("Mod \"{0}\" threw an error in the alarm {1} event, error:\n{2}\nmod disabled to mainain stability", global.mods[mod_index].name, i, e.message))
				}
			}

		}else if val <= -1{
			val = -1
			global.mods[global.mod_index_processed].alarms[i] = val	
		}
	}
}

function execute_mods_events(event_type_to_run, mod_index_temp = noone){
	if mod_index_temp == noone{
		var i = 0
		while i < array_length(global.mods)-1{
			global.mod_index_processed = i
			if global.mods[i].enabled || event_type_to_run == mod_execution_events.cleanup_event{
				__exec(event_type_to_run, i)
			}
			i++;
		}
	}else{
		global.mod_index_processed = mod_index_temp
		if event_type_to_run == mod_execution_events.create_event||event_type_to_run == mod_execution_events.cleanup_event{
			__exec(event_type_to_run, mod_index_temp)
		}
	}
	global.mod_index_processed = noone
}
#endregion

#region hooks
#macro audio_create_stream_base audio_create_stream 
#macro audio_create_stream audio_create_stream_hook

#macro sprite_add_base sprite_add
#macro sprite_add sprite_add_hook

#macro sprite_add_ext_base sprite_add_ext
#macro sprite_add_ext sprite_add_ext_hook

function audio_create_stream_hook(filename){
	if global.mod_index_processed == noone{
		var s = audio_create_stream_base(filename)
		return s
	}else{
		var sound
		try{
			sound = audio_create_stream_base(normalize_path(global.mods[global.mod_index_processed].path_to_mod+"\\"+filename))
			__add_sound(sound)
		}catch(e){
			trace("RiccyLoader: fuck you for parsing an invalid sound")
			trace("short error", e.message)
			trace("long error", e.longMessage)
			trace("script", e.script)
			trace("stack", e.stacktrace)
			sound = noone;
		}
		return sound
	}
	
}

function sprite_add_hook(fname, imgnumb, removeback, smooth, xorig, yorig){
	if global.mod_index_processed == noone{
		var s = sprite_add_base(fname, imgnumb, removeback, smooth, xorig, yorig)
		return s
	}else{
		var is_base64 = (string_pos(";", fname) > 0) && (string_pos(";base64,", fname) > 0) && (string_pos("data:", fname) > 0)
		var filename = fname
		var spr;
		if (is_base64){
			spr = sprite_add_base(fname, imgnumb, removeback, smooth, xorig, yorig)
		}else{
			if file_exists(normalize_path(global.mods[global.mod_index_processed].path_to_mod+"\\"+filename))
				spr = sprite_add_base(normalize_path(global.mods[global.mod_index_processed].path_to_mod+"\\"+filename), imgnumb, removeback, smooth, xorig, yorig)
			else
				spr = -1
		}
		
		return spr
	}
	return -1
}

function sprite_add_ext_hook(fname, imgnum, xorig, yorig, prefetch){
	if global.mod_index_processed == noone{
		var s = sprite_add_ext_base(fname, imgnum, xorig, yorig, prefetch)
		return s
	}else{
		var is_base64 = string_pos(";", fname) > 0 && string_pos("data:image/png;base64", fname) > 0
		var filename = fname
		var spr;
		if (is_base64){
			spr = sprite_add_ext_base(fname, imgnum, xorig, yorig, prefetch)
		}else{
			if file_exists(normalize_path(global.mods[global.mod_index_processed].path_to_mod+"\\"+filename))
				spr = sprite_add_ext_base(normalize_path(global.mods[global.mod_index_processed].path_to_mod+"\\"+filename), imgnum, xorig, yorig, prefetch)
			else
				spr = -1
		}
		
		return spr
	}
	return -1
}

function set_mod_alarm(index, value){
	if index >= array_length(global.mods[global.mod_index_processed].alarms){
		show_message(string("Mod \"{0}\" threw an error in the alarm(s) event, error:\nunable to access alarm out of bounds\nmod disabled to mainain stability", global.mods[global.mod_index_processed].name))
		global.mods[global.mod_index_processed].enabled = false;
		__cleanup(global.mod_index_processed)
		return noone
	}
	global.mods[global.mod_index_processed].alarms[index] = value
}

function get_mod_alarm(index){
	if index >= array_length(global.mods[global.mod_index_processed].alarms){
		show_message(string("Mod \"{0}\" threw an error in the alarm(s) event, error:\nunable to access alarm out of bounds\nmod disabled to mainain stability", global.mods[global.mod_index_processed].name))
		global.mods[global.mod_index_processed].enabled = false;
		__cleanup(global.mod_index_processed)
		return noone
	}
	return global.mods[global.mod_index_processed].alarms[index]
}

function set_mod_global(name, value){
	struct_set(global.mods[global.mod_index_processed].mod_globals, name, value)
}

function get_mod_global(name){
	if !struct_exists(global.mods[global.mod_index_processed].mod_globals, name) return noone
	
	return struct_get(global.mods[global.mod_index_processed].mod_globals, name)
}

globalvar hooks;
globalvar hooks_queue;
globalvar return_value_in_case_register_unregister_fails;

var compilers = check_for_avaiable_compilers();
globalvar riccyloader_is_gmlive_available;
globalvar riccyloader_is_catspeak_available;

hooks = [];
hooks_queue = [];
return_value_in_case_register_unregister_fails = noone;

riccyloader_is_gmlive_available = compilers[0];
riccyloader_is_catspeak_available =  compilers[1];

if !riccyloader_is_gmlive_available && !riccyloader_is_catspeak_available{
	show_message("No gmlive OR catspeak compiler avaiable, exiting...");
	game_end();
	exit;
}

if !riccyloader_is_gmlive_available || !riccyloader_is_catspeak_available{
	if !riccyloader_is_gmlive_available && riccyloader_is_catspeak_available{
		show_message("No gmlive, but found catspeak. Using catspeak, gmlive mods won't work!");
	}
	if riccyloader_is_gmlive_available && !riccyloader_is_catspeak_available{
		show_message("No catspeak compiler, but found gmlive. Using gmlive, catspeak mods won't work!");
	}
}

function __hook_already_exists(hook_name){
	try{
		for (var i = 0; i < array_length(hooks); i++){
			var hook = hooks[i]
			if hook.name == hook_name
				return true
		}
		return false
	}catch(e){
		return return_value_in_case_register_unregister_fails
	}
}

function riccyloader_get_hooks_list(){
	return hooks
}

function riccyloader_queue_hook_register(hook_name, func, signature_name=""){
	if variable_global_exists("mod_index_processed"){
		if global.mod_index_processed != noone{
			show_message("nice try...")
			return;
		}
	}
	var can_use_is_callable = true;
	try{
		var s = function(){}
		is_callable(s)
	}catch(e){
		can_use_is_callable = false;	
	}
	
	// if it exists, use it
	if can_use_is_callable{
		if !is_callable(func){
			trace("RiccyLoader: Can't register hook, reason: hook doesn't contain function!")
			return return_value_in_case_register_unregister_fails
		}
	} else{
		// LET'S GO GAMBLING!!!!
	}
	
	if __hook_already_exists(hook_name){
		trace("RiccyLoader: Can't register hook, reason: there is a hook with the same name!");
		return return_value_in_case_register_unregister_fails
	}
	
	if is_string_empty(signature_name){
		signature_name = hook_name;
	}
	
	if string_pos("(", signature_name) <= 0
		signature_name += "("
		
	if string_pos(")", signature_name) <= 0
		signature_name += ")"
	
	array_push(hooks_queue, {
		"name": hook_name,
		"func": func,
		"signature_name": signature_name,
		"action": hook_registering_states.create_hook
	})
	
	// now since we are using gmlive snippets
	// while they are faster
	// they also don't have updates functions
	// soo yeah we have to reload the mods
	// ..... for EVERY hook
	// fuck......
	

	return true
}

function riccyloader_queue_hook_unregister(hook_name){
	//for (var i = 0; i < array_length(hooks); i++){
	//	var hook = hooks[i]
	//	if hook.name == hook_name{
	//		array_delete(hooks, i, 1)
	//		live_function_delete(hook_name)
	//		return true
	//	}
	//}
	//return return_value_in_case_register_unregister_fails
	array_push(hooks_queue, {
		"hook_name": hook_name,
		"action": hook_registering_states.delete_hook
	})
}

//function riccyloader_queue_asset_register(asset_name){
//	asset_id = asset_get_index(asset_name)

//	function throw_err(){
//		trace("RiccyLoader: Asset is invalid!");
//	}
//	if asset_id!= -4 {
//		if object_exists(asset_id) || sprite_exists(asset_id) || room_exists(asset_id) 
//		|| path_exists(asset_id) || timeline_exists(asset_id) || sequence_exists(asset_id) || animcurve_exists(asset_id) || audio_exists(asset_id){
//		}
//		else{
//			throw_err()
//			exit;
//		}
//	}else{
//		throw_err()
//		exit
//	}
	
//	array_push(hooks_queue, {
//		"asset": asset_id,
//		"name": asset_name
//		"action": hook_registering_states.add_asset
//	})
//}

function riccyloader_apply_hooks(){
	for (var i = 0; i < array_length(hooks_queue); i++){
		var hook = hooks_queue[i]
		var action = hook.action
		switch action{
			case hook_registering_states.create_hook:
				var name = hook.name
				var func = hook.func
				var signature = hook.signature_name
				
				if riccyloader_is_gmlive_available
					live_function_add(signature, func);
					
				if riccyloader_is_catspeak_available
					Catspeak.interface.exposeFunction(name, func);
					
				array_push(hooks, {
					"name": name,
					"func": func,
				})

				break;
			case hook_registering_states.delete_hook:
				for (var j = 0; j < array_length(hooks); j++){
					var hook = hooks[j]
					
					if hook.name == hooks_queue[i].hook_name{
						array_delete(hooks, j, 1)
					
						if riccyloader_is_gmlive_available
							live_function_delete(hook.name)
						if riccyloader_is_catspeak_available{
							variable_struct_remove(Catspeak.interface.database, hook.name)
						}
					}
				}
				
				break;
			//case hook_registering_states.add_asset:
				//var asset_id = hooks[i].asset
				//var asset_name = hooks[i].name
				//if riccyloader_is_gmlive_available
				//	live_constant_add(asset_name, asset_id)
				
				//break;
		}
	}
	
	// now recreate the snippets
	with obj_modloader{
		global.mods[array_length(global.mods)-1].create();
	}
	
	hooks_queue = []
}

function _riccyloader_apply_hooks_noreload(){
	for (var i = 0; i < array_length(hooks_queue); i++){
		var hook = hooks_queue[i]
		var action = hook.action
		switch action{
			case hook_registering_states.create_hook:
				var name = hook.name
				var func = hook.func
				var signature = hook.signature_name
				
				if riccyloader_is_gmlive_available
					live_function_add(signature, func);
					
				if riccyloader_is_catspeak_available
					Catspeak.interface.exposeFunction(name, func);
					
				array_push(hooks, {
					"name": name,
					"func": func,
				})

				break;
			case hook_registering_states.delete_hook:
				for (var j = 0; j < array_length(hooks); j++){
					var hook = hooks[j]
					
					if hook.name == hooks_queue[i].hook_name{
						array_delete(hooks, j, 1)
					
						if riccyloader_is_gmlive_available
							live_function_delete(hook.name)
						if riccyloader_is_catspeak_available{
							variable_struct_remove(Catspeak.interface.database, hook.name)
						}
					}
				}
				
				break;
		}
	}
	
	hooks_queue = []
}

//function riccyloader_call_hook(hook_name, args=[]){
	
//}
#endregion

#region GMlive setup
function __add_sprite(sprite){
	array_push(global.mods[global.mod_index_processed].sprites_to_free, sprite);
}
function __add_surface(surface){
	array_push(global.mods[global.mod_index_processed].surfaces_to_free, surface);
}
function __add_buffer(buffer){
	array_push(global.mods[global.mod_index_processed].buffers_to_free, buffer);
}
function __add_sound(sound){
	array_push(global.mods[global.mod_index_processed].audio_to_free, sound);
}
function __add_ds(ds){
	array_push(global.mods[global.mod_index_processed].ds_to_free, ds);
}

function configure_gmlive_functions(){
	//trace(object_get_name(object_index))
	if object_index != _RICCYLOADER_OBJ_GMLIVE{
		trace("RiccyLoader: WARNING: configure_gmlive_functions used out of scope!")
		return;
		exit;
	}else{
		trace("RiccyLoader: Creating hooks & polyfills for GMLIVE...");
		live_function_add("struct_exists(struct, name)", struct_exists)
		live_function_add("struct_get(struct, name)", struct_get)
		live_function_add("struct_set(struct, name)", struct_set)
		live_function_add("struct_get_names(struct, name)", struct_get_names)
		live_function_add("struct_names_count(struct_id)", struct_names_count)
		live_function_add("struct_remove(struct, name)", struct_remove);
		
		live_function_add("array_contains(array, value, offset=0)", array_contains)	
		live_function_add("array_contains_ext(array, values, matchall=false, offset=0, length=undefined)", array_contains_ext)	
		live_function_add("array_concat()", array_concat)	
		live_function_add("array_first(array)", array_first)	
		live_function_add("array_last(array)", array_contains)	
		live_function_add("array_get_index(array, value, offset=0, length=undefined)", array_get_index)	
		live_function_add("array_any(array, func, offset=0, length=undefined)", array_any)	
		

	    live_function_add("sprite_add(fname, imgnumb, removeback, smooth, xorig, yorig)", function(fname, imgnumb, removeback, smooth, xorig, yorig){
	        var sprite = sprite_add(fname, imgnumb, removeback, smooth, xorig, yorig);
        
	        if (global.mod_index_processed != -4  && sprite_exists(sprite))
	            __add_sprite(sprite)
        
	        return sprite;
	    });
		
	    live_function_add("sprite_add_ext(fname, imgnumb, xorig, yorig, prefetch)", function(fname, imgnumb, xorig, yorig, prefetch){
	        var sprite = sprite_add_ext(fname, imgnumb, xorig, yorig, prefetch);
        
	        if (global.mod_index_processed != -4 && sprite_exists(sprite))
	            __add_sprite(sprite)
        
	        return sprite;
	    });
		
	    live_function_add("sprite_create_from_surface(id, x, y, w, h, removeback, smooth, xorig, yorig)", function(id, x, y, w, h, removeback, smooth, xorig, yorig){
	        var sprite = sprite_create_from_surface(id, x, y, w, h, removeback, smooth, xorig, yorig);
        
	        if (global.mod_index_processed != -4 && sprite_exists(sprite))
	            __add_sprite(sprite)
        
	        return sprite;
	    });
		
	    live_function_add("sprite_duplicate(ind)", function(ind){
	        var sprite = sprite_duplicate(ind);
        
	        if (global.mod_index_processed != -4)
	            __add_sprite(sprite)
        
	        return sprite;
	    });
		
	    live_function_add("sprite_replace(ind, fname, imgnumb, removeback, smooth, xorig, yorig)", function(ind, fname, imgnumb, removeback, smooth, xorig, yorig){
	        var old = sprite_duplicate(ind);
	        sprite_replace(ind, fname, imgnumb, removeback, smooth, xorig, yorig);
        
	        if (global.mod_index_processed != noone){
	            array_push(global.mods[global.mod_index_processed].sprites_to_free, {
	                sprite: ind,
	                old: old
	            });
	        }
	    });
		
	    live_function_add("sprite_assign(ind, source)", function(ind, source){
	        var old = sprite_duplicate(ind);
        
	        sprite_assign(ind, source);
        
	        if (global.mod_index_processed != noone){
	            array_push(global.mods[global.mod_index_processed].sprites_to_free, {
	                sprite: ind,
	                old: old
	            });
	        }
	    });
		
		
		live_function_add("surface_create(w, h, format=surface_rgba8unorm)", function(w, h, format=surface_rgba8unorm){
				// now you might be wondering why not use surface_create directly?
				// by doing this we bypass the strict gamemaker compile check aka
				// "wrong number of arguments for function surface_create"

				var c = surface_create
				try{
					var surf = c(w, h, format)
				}catch(e){
					var surf = c(w, h)
				}
				if global.mod_index_processed != noone{
					__add_surface(surf)
				}
				return surf
		})


		live_function_add("surface_create_ext(name, w, h)", function(name, w, h){
			var surf = surface_create_ext(name, w, h)
			if global.mod_index_processed != noone{
				__add_surface(surf)
			}
			return surf
		})
		
		live_function_add("buffer_create(size, type, alignment)", function(size, type, alignment){
			var buff = buffer_create(size, type, alignment)
			if global.mod_index_processed != noone{
				__add_buffer(buff)
			}
			return buff
		})		
		
		live_function_add("buffer_create_from_vertex_buffer(vertex_buffer, type, alignment)", function(vertex_buffer, type, alignment){
			var buff = buffer_create_from_vertex_buffer(vertex_buffer, type, alignment)
			if global.mod_index_processed != noone{
				__add_buffer(buff)
			}
			return buff
		})
		
		live_function_add("buffer_create_from_vertex_buffer_ext(vertex_buffer, type, alignment, start_vertex, num_vertices)", function(vertex_buffer, type, alignment, start_vertex, num_vertices){
			var buff = buffer_create_from_vertex_buffer_ext(vertex_buffer, type, alignment, start_vertex, num_vertices)
			if global.mod_index_processed != noone{
				__add_buffer(buff)
			}
			return buff
		})
				
		live_function_add("ds_grid_create(w, h)", function(w, h){
			var ds = ds_grid_create(w, h)
			if global.mod_index_processed != noone{
				__add_ds(ds)
			}
			return ds
		})
		live_function_add("ds_list_create()", function(){
			var ds = ds_list_create()
			if global.mod_index_processed != noone{
				__add_ds(ds)
			}
			return ds
		})

		live_function_add("ds_map_create()", function(){
			var ds = ds_map_create()
			if global.mod_index_processed != noone{
				__add_ds(ds)
			}
			return ds
		})

		live_function_add("ds_priority_create()", function(){
			var ds = ds_priority_create()
			if global.mod_index_processed != noone{
				__add_ds(ds)
			}
			return ds
		})

		live_function_add("ds_queue_create()", function(){
			var ds = ds_queue_create()
			if global.mod_index_processed != noone{
				__add_ds(ds)
			}
			return ds
		})

		live_function_add("ds_stack_create()", function(){
			var ds = ds_stack_create()
			if global.mod_index_processed != noone{
				__add_ds(ds)
			}
			return ds
		})
		
		live_function_add("audio_create_stream(filename)", function(filename){
			return audio_create_stream(filename)
		})
		
		// mod stuff
		live_function_add("set_mod_alarm(index, value)", function(index, value){
			return set_mod_alarm(index, value)
		})
		live_function_add("get_mod_alarm(index)", function(index){
			return get_mod_alarm(index)
		})
		
		live_function_add("set_mod_global(name, value)", function(name, value){
			return set_mod_global(name, value)
		})
		live_function_add("get_mod_global(value)", function(value){
			return get_mod_global(value)
		})
		
		live_function_add("instance_destroy([id, execute_event_flag])", function(a, b){
			return instance_destroy(a, b);
		});
		
		
		
		//live_function_add("riccyloader_apply_hooks()", function(){show_message("nice try...")})
		//live_function_add("riccyloader_get_hooks_list()", function(){show_message("nice try...")})
		//live_function_add("riccyloader_queue_hook_register(hook_name, func, signature)", function(a, b, c){show_message("nice try...")})
		//live_function_add("riccyloader_queue_hook_unregister(hook_name)", function(a){show_message("nice try...")})
		
		// polyfill
		live_variable_add("GM_is_sandboxed*", function(){
			return IS_SANDBOXXED
		})
		
		live_variable_add("RICCYLOADER_MOD_NAME*", function(){
			return RICCYLOADER_MOD_NAME
		})
		
		live_variable_add("fa_none*", function(){
			return fa_none
		})

		live_variable_add("sprite_add_ext_error_unknown*", function(){
			return sprite_add_ext_error_unknown
		})

		live_variable_add("sprite_add_ext_error_cancelled*", function(){
			return sprite_add_ext_error_cancelled
		})

		live_variable_add("sprite_add_ext_error_spritenotfound*", function(){
			return sprite_add_ext_error_spritenotfound
		})

		live_variable_add("sprite_add_ext_error_loadfailed*", function(){
			return sprite_add_ext_error_loadfailed
		})
		
		live_variable_add("sprite_add_ext_error_decompressfailed*", function(){
			return sprite_add_ext_error_decompressfailed
		})

		live_variable_add("sprite_add_ext_error_setupfailed*", function(){
			return sprite_add_ext_error_setupfailed
		})

		trace("RiccyLoader: INDEXING OK For GMLIVE");
	}
}
global.catspeak_function_replacement_list = []
function configure_catspeak_functions(){
	//trace(object_get_name(object_index))
	if object_index != obj_modloader{
		trace("RiccyLoader: WARNING: configure_catspeak_functions used out of scope!")
		return;
		exit;
	}else{
		trace("RiccyLoader: INDEXING for catspeak...")

		trace("RiccyLoader: Adding CATSPEAK hooks...");
		function add_catspeak_hook(name, func){
			array_push(global.catspeak_function_replacement_list, {"name": name, "func": func})
		}
		
		add_catspeak_hook("sprite_add", function(fname, imgnumb, removeback, smooth, xorig, yorig){
	        var sprite = sprite_add(fname, imgnumb, removeback, smooth, xorig, yorig);
        
	        if (global.mod_index_processed != -4  && sprite_exists(sprite))
	            __add_sprite(sprite)
        
	        return sprite;
	    })

	    
	    add_catspeak_hook("sprite_add_ext", function(fname, imgnumb, xorig, yorig, prefetch){
	        var sprite = sprite_add_ext(fname, imgnumb, xorig, yorig, prefetch);
        
	        if (global.mod_index_processed != -4 && sprite_exists(sprite))
	            __add_sprite(sprite)
        
	        return sprite;
	    });
		
	    add_catspeak_hook("sprite_create_from_surface", function(id, x, y, w, h, removeback, smooth, xorig, yorig){
	        var sprite = sprite_create_from_surface(id, x, y, w, h, removeback, smooth, xorig, yorig);
        
	        if (global.mod_index_processed != -4 && sprite_exists(sprite))
	            __add_sprite(sprite)
        
	        return sprite;
	    });
		
	    add_catspeak_hook("sprite_duplicate", function(ind){
	        var sprite = sprite_duplicate(ind);
        
	        if (global.mod_index_processed != -4)
	            __add_sprite(sprite)
        
	        return sprite;
	    });
		
	    add_catspeak_hook("sprite_replace", function(ind, fname, imgnumb, removeback, smooth, xorig, yorig){
	        var old = sprite_duplicate(ind);
	        sprite_replace(ind, fname, imgnumb, removeback, smooth, xorig, yorig);
        
	        if (global.mod_index_processed != noone){
	            array_push(global.mods[global.mod_index_processed].sprites_to_free, {
	                sprite: ind,
	                old: old
	            });
	        }
	    });
		
	    add_catspeak_hook("sprite_assign", function(ind, source){
	        var old = sprite_duplicate(ind);
        
	        sprite_assign(ind, source);
        
	        if (global.mod_index_processed != noone){
	            array_push(global.mods[global.mod_index_processed].sprites_to_free, {
	                sprite: ind,
	                old: old
	            });
	        }
	    });
		
		/*
			live_function_add("surface_create(w, h)", function(w, h, format=surface_rgba8unorm){
				var surf = surface_create(w, h, format)
				
				if global.mod_index_processed != noone{
					__add_surface(surf)
				}
				return surf
			})
		*/
		
		add_catspeak_hook("surface_create", function(w, h){
			var surf = surface_create(w, h)
				
			if global.mod_index_processed != noone{
				__add_surface(surf)
			}
			return surf
		})


		add_catspeak_hook("surface_create_ext", function(name, w, h){
			var surf = surface_create_ext(name, w, h)
			if global.mod_index_processed != noone{
				__add_surface(surf)
			}
			return surf
		})
		
		add_catspeak_hook("buffer_create", function(size, type, alignment){
			var buff = buffer_create(size, type, alignment)
			if global.mod_index_processed != noone{
				__add_buffer(buff)
			}
			return buff
		})		
		
		add_catspeak_hook("buffer_create_from_vertex_buffer", function(vertex_buffer, type, alignment){
			var buff = buffer_create_from_vertex_buffer(vertex_buffer, type, alignment)
			if global.mod_index_processed != noone{
				__add_buffer(buff)
			}
			return buff
		})
		
		add_catspeak_hook("buffer_create_from_vertex_buffer_ext", function(vertex_buffer, type, alignment, start_vertex, num_vertices){
			var buff = buffer_create_from_vertex_buffer_ext(vertex_buffer, type, alignment, start_vertex, num_vertices)
			if global.mod_index_processed != noone{
				__add_buffer(buff)
			}
			return buff
		})
		
		add_catspeak_hook("ds_grid_create", function(w, h){
			var ds = ds_grid_create(w, h)
			if global.mod_index_processed != noone{
				__add_ds(ds)
			}
			return ds
		})
		add_catspeak_hook("ds_list_create", function(){
			var ds = ds_list_create()
			if global.mod_index_processed != noone{
				__add_ds(ds)
			}
			return ds
		})

		add_catspeak_hook("ds_map_create", function(){
			var ds = ds_map_create()
			if global.mod_index_processed != noone{
				__add_ds(ds)
			}
			return ds
		})

		add_catspeak_hook("ds_priority_create", function(){
			var ds = ds_priority_create()
			if global.mod_index_processed != noone{
				__add_ds(ds)
			}
			return ds
		})

		add_catspeak_hook("ds_queue_create", function(){
			var ds = ds_queue_create()
			if global.mod_index_processed != noone{
				__add_ds(ds)
			}
			return ds
		})

		add_catspeak_hook("ds_stack_create", function(){
			var ds = ds_stack_create()
			if global.mod_index_processed != noone{
				__add_ds(ds)
			}
			return ds
		})
		
		add_catspeak_hook("audio_create_stream", function(filename){
			return audio_create_stream(filename)
		})
		
		// mod stuff
		add_catspeak_hook("set_mod_alarm", function(index, value){
			return set_mod_alarm(index, value)
		})
		add_catspeak_hook("get_mod_alarm", function(index){
			return get_mod_alarm(index)
		})
		
		add_catspeak_hook("set_mod_global", function(name, value){
			return set_mod_global(name, value)
		})
		
		add_catspeak_hook("get_mod_global", function(value){
			return get_mod_global(value)
		})
		
		//add_catspeak_hook("riccyloader_apply_hooks()", function(){show_message("nice try...")})
		//add_catspeak_hook("riccyloader_get_hooks_list()", function(){show_message("nice try...")})
		//add_catspeak_hook("riccyloader_queue_hook_register(hook_name, func, signature)", function(a, b, c){show_message("nice try...")})
		//add_catspeak_hook("riccyloader_queue_hook_unregister(hook_name)", function(a){show_message("nice try...")})
		
		// polyfill
		Catspeak.interface.exposeConstant("GM_is_sandboxed", IS_SANDBOXXED)
		Catspeak.interface.exposeConstant("RICCYLOADER_MOD_NAME", RICCYLOADER_MOD_NAME)
		
		for (var i = 0; i < array_length(global.catspeak_function_replacement_list); i++){
			var name = global.catspeak_function_replacement_list[i].name
			var func = global.catspeak_function_replacement_list[i].func
			Catspeak.interface.exposeFunction(name, func);
		}
		trace("RiccyLoader: CATSPEAK Hooks and indexes OK");
	}
}
#endregion

function configure_assets(){
	assets = [];
	function add_asset(name, _id){
		array_push(assets, {"name":name,"asset_id":_id})
	}
	
	var func_to_call = [
		object_exists,
		sprite_exists,
		font_exists,
		audio_exists,
		room_exists,
		path_exists,
		timeline_exists
	]
	
	var func_to_get_name = [
		object_get_name,
		sprite_get_name,
		font_get_name,
		audio_get_name,
		room_get_name,
		path_get_name,
		timeline_get_name,
	]
	
	for (var i = 0; i < array_length(func_to_call); i++){
		var _s = 0
		var func_exists = func_to_call[i]
		var func_get_name = func_to_get_name[i]
		while func_exists (_s){
			add_asset(func_get_name(_s), _s)
			_s++;
		}
	}
	
	while (array_length(assets)){
	    f = array_pop(assets);
		if riccyloader_is_gmlive_available
		    live_constant_add(f.name, f.asset_id);
		if riccyloader_is_catspeak_available
			Catspeak.interface.exposeAsset(f.name);
	}
}

#region gmlive & catspeak checks
function check_for_avaiable_compilers(){
	var gmlive_exists = false;
	var catspeak_exists = false;
	
#region gmlive check
	var gmlive_obj = _RICCYLOADER_OBJ_GMLIVE
	
	var scr = asset_get_index("GMLive")
	if scr != 1 && script_exists(scr) && gmlive_obj != -1 && object_exists(gmlive_obj){
		//if instance_exists(obj_gmlive)
		trace("RiccyLoader: FOUND GMLIVE");
		gmlive_exists = true;
	}
#endregion

#region catspeak check
	var scr_catspeak_codegen_ind = asset_get_index("scr_catspeak_codegen")
	var scr_catspeak_lang_meow_lexer_ind = asset_get_index("scr_catspeak_lang_meow_lexer")
	if scr_catspeak_codegen_ind != -1 && scr_catspeak_lang_meow_lexer_ind != -1 && script_exists(scr_catspeak_codegen_ind) && script_exists(scr_catspeak_lang_meow_lexer_ind){
		trace("RiccyLoader: FOUND CATSPEAK");
		catspeak_exists = true;
	}
#endregion

	return [gmlive_exists, catspeak_exists]
}
#endregion
