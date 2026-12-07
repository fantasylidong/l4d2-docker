#!/bin/bash

# $(pwd) = /home/louis

mysql_exists() {
	local value="${mysqlexist:-false}"
	case "$value" in
		1|[Tt][Rr][Uu][Ee]|[Yy][Ee][Ss]|[Oo][Nn]) return 0 ;;
		*) return 1 ;;
	esac
}

autoupdate_mode() {
	if mysql_exists; then
		printf '2\n'
	else
		printf '1\n'
	fi
}

configureautoupdate() {
	local mode
	mode="$(autoupdate_mode)"
	sed -i -E "s/join_autoupdate[[:space:]]+[0-2]/join_autoupdate $mode/g" /home/louis/l4d2/left4dead2/cfg/cfgogl/*/shared_settings.cfg
}

main() {
	# plugins Config
	if [ ! -d "/home/louis/l4d2/left4dead2/addons/sourcemod/" ]; then
		if [ "$plugin" = "anne" ]; then
			cp -r /home/louis/anne/* l4d2/
			if [ "$cloud" = "true" ]; then
				cloudconfig
			else
				localconfig
			fi
			oldpluginpackage
			echo "anne plugins packge installed"
		fi

		if [ "$plugin" = "purecoop" ]; then
			cp -r /home/louis/purecoop/* /home/louis/l4d2/left4dead2/
			echo "purecoop plugins packge installed"
			oldpluginpackage
		fi

		if [ "$plugin" = "neko" ]; then
			cp -r /home/louis/neko/* l4d2/left4dead2/
			copydanceresource
			echo "neko plugins packge installed"
			oldpluginpackage
		fi

		if [ "$plugin" = "zone" ]; then
			cp -r /home/louis/CompetitiveWithAnne/* /home/louis/l4d2/left4dead2/
			copydanceresource
			echo "zone plugins packge installed"
			if [ "$cloud" = "true" ]; then
				cloudconfig
			else
				localconfig
			fi
			anneremovemysql
			newpluginpackage
			if [ -n "$VSPLAYERS" ]; then
				sed -i "s/mv_maxplayers\ 8/mv_maxplayers\ $PLAYERS/g" /home/louis/l4d2/left4dead2/cfg/server.cfg
			fi
		fi

		if [ "$plugin" = "pureversus" ]; then
			cp -r /home/louis/100tickPureVersus/* /home/louis/l4d2/left4dead2/
			copydanceresource

			if [ -n "$PORT" ]; then
				sed -i "s/2351/$PORT/g" /home/louis/l4d2/left4dead2/addons/sourcemod/data/hostname.txt
			fi

			if [ -n "$hostname" ]; then
				sed -i "s/电信服进阶写实包抗/$hostname/g" /home/louis/l4d2/left4dead2/addons/sourcemod/data/hostname.txt
			fi

			echo "pure versus packge installed"
			oldpluginpackage
		fi

		#if [ "$cloud" = "false" ];
		#then
		#	#localserver change to static local ip
		#	sed -i 's/home.trygek.com/10.0.0.4/g' /home/louis/l4d2/left4dead2/addons/sourcemod/configs/databases.cfg
		#	sed -i 's/12345/3306/g' /home/louis/l4d2/left4dead2/addons/sourcemod/configs/databases.cfg
		#fi

		#region setting
		echo -e "\nsv_region \"$REGION\"" >>/home/louis/l4d2/left4dead2/cfg/server.cfg
		if [ -n "$steamid" ]; then
			echo -e "\n\"$steamid\" \"99:z\"" >>/home/louis/l4d2/left4dead2/addons/sourcemod/configs/admins_simple.ini
		fi

		#server language setting
		#if [ -n "$lang" ]; then
		#	sed -i "s/\"ServerLang\"\	\"en\"/\"ServerLang\"\	\"$lang\"/g" /home/louis/l4d2/left4dead2/addons/sourcemod/configs/core.cfg
		#else
		#	sed -i "s/\"ServerLang\"\	\"en\"/\"ServerLang\"\	\"chi\"/g" /home/louis/l4d2/left4dead2/addons/sourcemod/configs/core.cfg
		#fi

		#修改accelator log report
		if [ -n "$steam64" ] && [ -f /home/louis/l4d2/left4dead2/addons/sourcemod/configs/core.cfg ]; then
			local escaped_steam64="${steam64//\\/\\\\}"
			escaped_steam64="${escaped_steam64//\//\\/}"
			escaped_steam64="${escaped_steam64//&/\\&}"
			sed -i -E "s/^([[:space:]]*\"MinidumpAccount\"[[:space:]]+)\"[^\"]*\"/\1\"$escaped_steam64\"/" /home/louis/l4d2/left4dead2/addons/sourcemod/configs/core.cfg
		fi

		#修改updaterfrequence
		if [ -n "$freqency" ]; then
			sed -i "s/nb_update_frequency\ 0.024/nb_update_frequency\ 0.0$freqency/" /home/louis/l4d2/left4dead2/cfg/server.cfg
		fi

		#修改数据库地址
		if [ -n "$mysql" ]; then
			sed -i "s/home.trygek.com/$mysql/g" /home/louis/l4d2/left4dead2/addons/sourcemod/configs/databases.cfg
		fi

		#修改数据库端口
		if [ -n "$mysqlport" ]; then
			sed -i "s/12345/$mysqlport/g" /home/louis/l4d2/left4dead2/addons/sourcemod/configs/databases.cfg
		fi

		#修改数据库用户名
		if [ -n "$mysqluser" ]; then
			sed -i "s/morzlee/$mysqluser/g" /home/louis/l4d2/left4dead2/addons/sourcemod/configs/databases.cfg
		fi

		#修改数据库密码
		if [ -n "$mysqlpassword" ]; then
			sed -i "s/anne123/$mysqlpassword/g" /home/louis/l4d2/left4dead2/addons/sourcemod/configs/databases.cfg
		fi

		#修改模型下载链接
		if [ -n "$mysqlpassword" ]; then
			sed -i "s/sb.trygek.com/$dlurl/g" /home/louis/l4d2/left4dead2/cfg/server.cfg
		fi

		#private,把服务器设为只允许组员第一个进入
		if [ -n "$private" ]; then
			if [ "$plugin" = "zone" ]; then
				sed -i "s/sm_cvar\ sv_steamgroup_exclusive/\/\/sm_cvar\ sv_steamgroup_exclusive/g" /home/louis/l4d2/left4dead2/cfg/server.cfg
				sed -i "s/sv_steamgroup_exclusive/\/\/sv_steamgroup_exclusive/g" /home/louis/l4d2/left4dead2/cfg/server.cfg
				echo "sm_cvar join_enable_autolobbycontrol 1" >>/home/louis/l4d2/left4dead2/cfg/server.cfg
			else
				sed -i "s/sm_cvar\ sv_steamgroup_exclusive\ 0/sm_cvar\ sv_steamgroup_exclusive\ 1/g" /home/louis/l4d2/left4dead2/cfg/server.cfg
				sed -i "s/sv_steamgroup_exclusive\ 0/sv_steamgroup_exclusive\ 1/g" /home/louis/l4d2/left4dead2/cfg/server.cfg
			fi
		fi

		if [ "$lobby" = "true" ]; then
			sed -i "s/sv_allow_lobby_connect_only/\/\/sv_allow_lobby_connect_only/g" /home/louis/l4d2/left4dead2/cfg/server.cfg
			echo "sm_cvar sv_hosting_lobby 1" >>/home/louis/l4d2/left4dead2/cfg/server.cfg
			if [ "$plugin" = "zone" ]; then
				sed -i "/sm_killlobbyres/d" /home/louis/l4d2/left4dead2/cfg/cfgogl/*/shared_settings.cfg
				sed -i "/confogl_addcvar\ sv_allow_lobby_connect_only\ 0/d" /home/louis/l4d2/left4dead2/cfg/cfgogl/*/shared_cvars.cfg
				sed -i "s/confogl_match_killlobbyres\ \ \ \ \ \ \ \ \ \ \"1\"/confogl_match_killlobbyres\ \ \ \ \ \ \ \ \ \ \"0\"/g" /home/louis/l4d2/left4dead2/cfg/cfgogl/*/shared_cvars.cfg
			fi
		fi

  		if [ "$password" = "false" ]; then
			sed -i "s/rcon_password/\/\/rcon_password/g" /home/louis/l4d2/left4dead2/cfg/server.cfg
		fi

		if [ -n "$hidden" ]; then
			echo -e "\nsv_tags\ hidden" >>/home/louis/l4d2/left4dead2/cfg/server.cfg
		fi

		if [ -n "$serverid" ]; then
			sed -i "47 s/\"2\"/\"$serverid\"/" /home/louis/l4d2/left4dead2/addons/sourcemod/configs/sourcebans/sourcebans.cfg
		fi

			#delete motd
			rm /home/louis/l4d2/left4dead2/*motd.txt
			rm /home/louis/l4d2/left4dead2/*host.txt
		fi

	if [ "${plugin:-}" = "zone" ] && [ -d /home/louis/l4d2/left4dead2/cfg/cfgogl ]; then
		configureautoupdate
	fi
}

oldpluginpackage() {
	echo -e "\n\"$steamid\" \"99:z\"" >>/home/louis/l4d2/left4dead2/addons/sourcemod/configs/admins_simple.ini
	echo "sv_steamgroup \"$steamgroup\"" >>/home/louis/l4d2/left4dead2/cfg/server.cfg
	echo "rcon_password \"$password\"" >>/home/louis/l4d2/left4dead2/cfg/server.cfg
}
newpluginpackage() {
	sed -i "s/13333337/$steamgroup/g" /home/louis/l4d2/left4dead2/cfg/server.cfg
	sed -i "s/CompetitiveRework/annehappy/g" /home/louis/l4d2/left4dead2/cfg/server.cfg
	sed -i "s/WowYouKnowThePasswordHere/$password/g" /home/louis/l4d2/left4dead2/cfg/server.cfg
}
cloudconfig() {
	#cloud server settings
	#插件处理hidden
	#echo -e "\nsv_tags hidden" >> /home/louis/l4d2/left4dead2/cfg/server.cfg
	#sed -i "s/nb_update_frequency\ 0.014/nb_update_frequency\ 0.024/" /home/louis/l4d2/left4dead2/cfg/server.cfg
	#sed -i "s/fps_max\ 150/fps_max\ 0/" /home/louis/l4d2/left4dead2/cfg/server.cfg
	if [ ! -n "$serverid" ]; then
		sed -i "47 s/\"2\"/\"16\"/" /home/louis/l4d2/left4dead2/addons/sourcemod/configs/sourcebans/sourcebans.cfg
	fi
	#cp /home/louis/l4d2/left4dead2/addons/hostname.txt /home/louis/l4d2/left4dead2/addons/sourcemod/configs/hostname/
	cp /home/louis/l4d2/left4dead2/addons/advertisements* /home/louis/l4d2/left4dead2/addons/sourcemod/configs/
	cp /home/louis/l4d2/left4dead2/addons/admins_simple.ini /home/louis/l4d2/left4dead2/addons/sourcemod/configs/
	cp /home/louis/l4d2/left4dead2/addons/shared_plugins.cfg /home/louis/l4d2/left4dead2/cfg/cfgogl/annehappy/shared_plugins.cfg
}

localconfig() {
	rm /home/louis/l4d2/left4dead2/addons/sourcemod/plugins/optional/specrates.smx
	if [ "$challenge" != "true" ]; then
		sed -i "s/fps_max\ 0/fps_max\ 150/" /home/louis/l4d2/left4dead2/cfg/server.cfg
	else
		sed -i "18 s/0/1/" /home/louis/l4d2/left4dead2/cfg/addonconfig.cfg
		sed -i "s/nb_update_frequency\ 0.024/nb_update_frequency\ 0.014/" /home/louis/l4d2/left4dead2/cfg/server.cfg
		echo -e "\nsm plugins load anticheat/l4d2_nobhaps.smx" >>/home/louis/l4d2/left4dead2/cfg/generalfixes.cfg
	fi
	if [ "$PORT" = "2330" ]; then
		#git -C /home/louis/CompetitiveWithAnne/ checkout test
		cp -r /home/louis/CompetitiveWithAnne/* l4d2/left4dead2/
		rm /home/louis/l4d2/left4dead2/addons/sourcemod/plugins/optional/AnneHappy/sam_vs.smx
		sed -i "256 s/-secure/-insecure/" /home/louis/entrypoint.sh
	fi
	if [ "$PORT" = "2340" ]; then
		sed -i 's/AnneHappy6.cfg/AnneHappy4.cfg/g' /home/louis/l4d2/left4dead2/cfg/cfgogl/annehappy/confogl_plugins.cfg
		sed -i 's/ai_Tank_StopDistance\ 135/ai_Tank_StopDistance\ 145/' /home/louis/l4d2/left4dead2/cfg/vote/hard_off.cfg
		sed -i 's/ai_TankAirAngleRestrict\ 57/ai_TankAirAngleRestrict\ 60/' /home/louis/l4d2/left4dead2/cfg/vote/hard_off.cfg
	fi
	if [ "$PORT" = "2341" ]; then
		sed -i 's/AnneHappy6.cfg/AnneHappy5.cfg/g' /home/louis/l4d2/left4dead2/cfg/cfgogl/annehappy/confogl_plugins.cfg
		sed -i 's/ai_Tank_StopDistance\ 135/ai_Tank_StopDistance\ 140/' /home/louis/l4d2/left4dead2/cfg/vote/hard_off.cfg
		sed -i 's/ai_TankAirAngleRestrict\ 57/ai_TankAirAngleRestrict\ 60/' /home/louis/l4d2/left4dead2/cfg/vote/hard_off.cfg
	fi
	if [ "$PORT" = "2342" ]; then
		sed -i 's/ai_Tank_StopDistance\ 135/ai_Tank_StopDistance\ 135/' /home/louis/l4d2/left4dead2/cfg/vote/hard_off.cfg
		sed -i 's/ai_TankAirAngleRestrict\ 57/ai_TankAirAngleRestrict\ 60/' /home/louis/l4d2/left4dead2/cfg/vote/hard_off.cfg
	fi
}
copydanceresource() {
	if [ -d /home/louis/anne/left4dead2 ]; then
		cp -r /home/louis/anne/left4dead2/sound/ /home/louis/l4d2/left4dead2/
		cp -r /home/louis/anne/left4dead2/models/ /home/louis/l4d2/left4dead2/
		cp -r /home/louis/anne/left4dead2/materials/ /home/louis/l4d2/left4dead2/
	fi
}
anneremovemysql() {
	#修改hostname插件端口对应port环境变量
	if [ -n "$PORT" ]; then
		sed -i "s/2330/$PORT/g" /home/louis/l4d2/left4dead2/addons/sourcemod/configs/hostname/hostname.txt
	fi

	if [ -n "$hostname" ]; then
		sed -i "s/Anne电信测试服/$hostname/g" /home/louis/l4d2/left4dead2/addons/sourcemod/configs/hostname/hostname.txt
	fi

	if ! mysql_exists; then
		local plugin_dir=/home/louis/l4d2/left4dead2/addons/sourcemod/plugins
		local removals=(
			extend/l4d_stats
			extend/sbpp_admcfg
			extend/sbpp_checker
			extend/sbpp_comms
			extend/sbpp_main
			extend/sbpp_report
			extend/sbpp_sleuth
			extend/lilac
			extend/chatlog
			extend/veterans
			extend/l4d2_damage_show
			extend/l4d2_blacklist
			extend/l4d2_hitsound
			extend/l4d2_scripted_hud
			extend/global_chat
			extend/l4d_player_count_unload_mode
			optional/AnneHappy/annehappy_dynamic_ai_difficulty
			optional/AnneHappy/anne_traitor_quota
		)
		local plugin
		for plugin in "${removals[@]}"; do
			rm -f "$plugin_dir/$plugin.smx"
		done
		rm -f "$plugin_dir/extend/rpg.smx"
		cp /home/louis/l4d2/left4dead2/addons/sourcemod/plugins/disabled/rpg.smx /home/louis/l4d2/left4dead2/addons/sourcemod/plugins/extend/
	fi
}

if [[ "${BASH_SOURCE[0]}" == "$0" ]]; then
	main
fi
