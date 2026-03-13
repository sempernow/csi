##############################################################################
## Makefile.settings : Environment Variables for Makefile(s)
include Makefile.settings
# … ⋮ ︙ • ● – — ™ ® © ± ° ¹ ² ³ ¼ ½ ¾ ÷ × ₽ € ¥ £ ¢ ¤ ♻ ⚐ ⚑ ✪ ❤  \ufe0f
# ☢ ☣ ☠ ¦ ¶ § † ‡ ß µ Ø ƒ Δ ☡ ☈ ☧ ☩ ✚ ☨ ☦ ☓ ♰ ♱ ✖  ☘  웃 𝐀𝐏𝐏 🡸 🡺 ➔
# ℹ️ ⚠️ ✅ ⌛ 🚀 🚧 🛠️ 🔧 🔍 🧪 👈 ⚡ ❌ 💡 🔒 📊 📈 🧩 📦 🥇 ✨️ 🔚
##############################################################################
## Environment variable rules:
## - Any TRAILING whitespace KILLS its variable value and may break recipes.
## - ESCAPE only that required by the shell (bash).
## - Environment hierarchy:
##   - Makefile environment OVERRIDEs OS environment lest set using `?=`.
##     - `FOO ?= bar` is overridden by parent setting; `export FOO=new`.
##     - `FOO :=`bar` is NOT overridden by parent setting.
##   - Docker YAML `env_file:` OVERRIDEs OS and Makefile environments.
##   - Docker YAML `environment:` OVERRIDEs YAML `env_file:`.
##   - CMD-inline OVERRIDEs ALL REGARDLESS; `make recipeX FOO=new BAR=new2`.


##############################################################################
## Recipes : Meta

menu :
	$(INFO) "🚧  External Storage Provisioners (CSI)"
	@echo "csi-local    : Install local-path-provisioner"
	@echo "csi-nfs      : Install chart of a K8s CSI External Provisioner and SC of NFS-type storage"
	@echo "  -down      : Teardown the chart"
	@echo "  -test      : Test dynamic PV provisioning and write access thereto by Pod/PVC manifest"
	@echo "  -test-down : Teardown the test Pod/PVC/PV"
	@echo "csi-smb      : K8s csi-driver-smb ..."
	@echo " -host       : Configure nodes for CIFS (SMB) mounts"
	@echo " -krb-status:  klist"
	@echo " -host-mount : Mount the SMB share at nodes"
	@echo " -host-test  : Verify R/W access to node mount by smb user"
	@echo " -host-umount: Unmount the SMB share at nodes"
	@echo " -chart-prep : Muster the helm chart artifacts"
	@echo " -up         : Install/Upgrade K8s csi-driver-smb"
	@echo " -get        : kubectl get ..."
	@echo " -down       : Teardown K8s csi-driver-smb"
	@echo " -test-up    : Apply the SMB-test app"
	@echo " -test-get   : kubectl get ..."
	@echo " -test-down  : Delete the SMB-test app"
	@echo "csi-rook-up  : Install Rook Operator / Ceph "
	@echo "csi-rook-down: Teardown Rook Operator / Ceph "
	$(INFO) "🔍  Inspect : Hosts"
	@echo "status       : Print targets' status"
	@echo "ausearch     : All recent denied"
	@echo "sealert      : sealert -l '*'"
	@echo "net          : Interfaces' info"
	@echo "link         : L2"
	@echo "route        : L3"
	@echo "ruleset      : nftables rulesets"
	@echo "iptables     : iptables"
	@echo "ipvs         : List the IPVS table"
	@echo "psk          : ps of K8s processes"
	@echo "psrss        : ps sorted by RSS usage"
	@echo "pscpu        : ps sorted by CPU usage"
	@echo "df           : df -hT"
	$(INFO) "🔍  Inspect : K8s API"
	@echo "journal      : kubelet logs … --since='${ADMIN_JOURNAL_SINCE}' (per node)"
	@echo "version      : GET /version"
	@echo "health       : GET /livez, /readyz"
	@echo "apiserver    : Timeout errors of K8s API server logs"
	@echo "events       : kubectl events -A --sort-by=.lastTimestamp |tail -n 50"
	$(INFO) "🧪  Test"
	@echo "uniq         : K8s requires each node have a unique hostname, product ID, and network device MAC"
	@echo "iostat       : Disk I/O : See '*_await' (req/resp latency [ms]) and '%util'(ization)"
	@echo "fio          : etcd fsync 99-th percentile latency"
	$(INFO) "🛠️  Maintenance : Host"
	@echo "userrc       : Configure targets' bash shell (See https://${ADMIN_USER_CONF}.git)"
	$(INFO) "🛠️  Maintenance : K8s"
	@echo "prune        : Delete all (problemed) Pods of STATUS: ${ADMIN_PODS_PRUNE}"
	@echo "crictl       : containerd status"
	@echo "  -pods      : Pods of containerd"
	@echo "  -ready     : Delete all containerd Pods in 'NotReady' status"
	$(INFO) "🛠️  Maintenance : Meta"
	@echo "env          : Print the make environment"
	@echo "mode         : Fix folder and file modes of this project"
	@echo "eol          : Fix line endings : Convert all CRLF to LF"
	@echo "html         : Process all markdown (MD) to HTML"
	@echo "commit       : Commit and push this source"
	@echo "bundle       : Create ${PRJ_ROOT}.bundle"

env :
	$(INFO) 'Environment'
	@echo "PWD=${PRJ_ROOT}"
	@env |grep DOMAIN_ |grep -v HALB
	@echo
	@env |grep HALB_ |sort
	@echo
	@env |grep K8S_ |grep -v ADMIN |sort
	@echo
	@env |grep ADMIN_ |sort
	@env |grep ANSIBASH_ |sort

eol :
	find . -type f ! -path '*/.git/*' -exec dos2unix {} \+
mode :
	find . -type d ! -path './.git/*' -exec chmod 755 "{}" \;
	find . -type f ! -path './.git/*' -exec chmod 640 "{}" \;
#	find . -type f ! -path './.git/*' -iname '*.sh' -exec chmod 755 "{}" \;
tree :
	tree -d |tee tree-d
html :
	find . -type f ! -path './.git/*' -name '*.md' -exec md2html.exe "{}" \;
commit push : html mode
	gc && git push && gl && gs
bundle :
	git bundle create ${PRJ_ROOT}.bundle --all

##############################################################################
## Recipes : Cluster

# Scan subnet (CIDR) for IP addresses in use (running machines).
# - Manually validate that HALB_VIP is set to an *unused* address (within subnet CIDR).
# - Note this does not guarantee that an available VIP will remain so.
# - Protecting a VIP requires network admin.
scan :
	sudo nmap -sn ${HALB_CIDR} \
	    |tee ${ADMIN_SRC_DIR}/logs/${LOG_PRE}.scan.nmap.${UTC}.log
#	sudo arp-scan --interface ${HALB_DEVICE} --localnet \
#	    |tee ${ADMIN_SRC_DIR}/logs/${LOG_PRE}.scan.arp-scan.${UTC}.log

status hello :
	@ansibash 'printf "%12s: %s\n" SELinux $$(getenforce) \
	    && printf "%12s: %s\n" firewalld $$(systemctl is-active firewalld.service) \
	    && printf "%12s: %s\n" haproxy $$(systemctl is-active haproxy) \
	    && printf "%12s: %s\n" keepalived $$(systemctl is-active keepalived) \
	    && printf "%12s: %s\n" containerd $$(systemctl is-active containerd) \
	    && printf "%12s: %s\n" kubelet $$(systemctl is-active kubelet) \
	    && printf "%12s: %s\n" Kernel $$(uname -r) \
	    && printf "%12s:%s\n" uptime "$$(uptime)" \
	'
ausearch :
	ansibash sudo ausearch -m AVC,USER_AVC,SELINUX_ERR,USER_SELINUX_ERR -ts recent \
	  |tee ${ADMIN_SRC_DIR}/logs/${LOG_PRE}.ausearch.${UTC}.log
sealert :
	ansibash 'sudo sealert -l "*" |grep -e == -e "Source Path" -e "Last Seen" |grep -v 2024 |grep -B1 -e == -e "Last Seen"'
net :
	ansibash '\
	    sudo nmcli dev status; \
	    ip -brief addr; \
	'
link :
	ansibash ip link 
route :
	ansibash ip route 
ruleset :
	ansibash sudo nft list ruleset
iptables :
	ansibash sudo iptables -L -n -v
ipvs :
	ansibash sudo ipvsadm -L -n

psrss :
	ansibash psrss
pscpu :
	ansibash pscpu
df :
	ansibash df -hT |grep -e == -e File -e xfs -e nfs

# Configure bash shell of target hosts using the declared Git project
userrc :
	ansibash 'git clone https://github.com/sempernow/userrc 2>/dev/null || echo ok'
	ansibash 'pushd userrc && git pull && make sync-user && make user && echo ✅ Updated!'

reboot : reboot-hard
reboot-hard :
	@echo -e "  ⚠️ : HARD reboot of hosts: ${ADMIN_TARGET_LIST}"
	ansibash sudo reboot
upgrade :
	ansibash 'sudo dnf makecache || echo "⚠️  ERR : $$?"' 
	ansibash 'sudo dnf -y --color=never upgrade || echo "⚠️  ERR : $$?"' \
	    |tee ${ADMIN_SRC_DIR}/logs/${LOG_PRE}.upgrade.${UTC}.log

conf-sudoer :
	bash make.recipes.sh sudoer \
	    |tee ${ADMIN_SRC_DIR}/logs/${LOG_PRE}.conf-sudoer.${UTC}.log

journal journald journalctl :
	ansibash "sudo journalctl --no-pager -u kubelet --since='${ADMIN_JOURNAL_SINCE}' |grep -i error"

iperf :
	bash ${ADMIN_SRC_DIR}/observability/metrics/iperf3/k8s-iperf.sh ${port} || echo
iostat :
	ansibash iostat -xmd 2 5

csi_nfs_dir := csi-driver-nfs
csi-nfs : csi-nfs2
csi-nfs-down : csi-nfs2-down
csi-nfs-test : csi-nfs2-test
csi-nfs-test-down : csi-nfs2-test-down
csi-nfs2 :
	pushd ${csi_nfs_dir} \
	    && bash csi-driver-nfs.sh install
csi-nfs2-down :
	pushd ${csi_nfs_dir} \
	    && bash csi-driver-nfs.sh teardown
csi-nfs2-test : 
	kubectl create ns csi-test
	kubectl apply -n csi-test -f ${csi_nfs_dir}/csi-driver-nfs-test.yaml 
	kubectl apply -n csi-test -f ${csi_nfs_dir}/csi-driver-nfs-test-secure.yaml 
csi-nfs2-test-down : 
	kubectl delete -n csi-test -f ${csi_nfs_dir}/csi-driver-nfs-test.yaml 
	kubectl delete -n csi-test -f ${csi_nfs_dir}/csi-driver-nfs-test-secure.yaml 
	kubectl delete ns csi-test
csi-nfs1 :
	pushd nfs-subdir-external-provisioner \
	    && bash nfs-subdir-provisioner.sh
csi-nfs1-test : 
	kubectl apply -f nfs-subdir-external-provisioner/app.test-nfs.yaml 

smb_krb5_user := svc-smb-rw
#smb_pass := $(shell agede ${ADMIN_SRC_DIR}/csi-driver-smb/svc-smb-rw.creds.age)
# Domain is in NetBIOS name format: EXAMPLE, not EXAMPLE.COM
smb_short := LIME
smb_long  := LIME.LAN
csi-smb-host : csi-smb-keytab csi-smb-creds
	ansibash 'type -t klist || sudo dnf -y install cifs-utils krb5-workstation'
	ansibash -u ${ADMIN_SRC_DIR}/csi-driver-smb/csi-driver-smb.sh
	ansibash sudo bash csi-driver-smb.sh chartNodePrep ${smb_krb5_user}
	ansibash sudo bash csi-driver-smb.sh installTools ${smb_krb5_user}
	ansibash sudo bash csi-driver-smb.sh krbKeytabInstall ${smb_krb5_user}
	ansibash sudo bash csi-driver-smb.sh krbTktService ${smb_krb5_user} ${smb_long}
	ansibash bash csi-driver-smb.sh krbTktStatus ${smb_krb5_user}
csi-smb-keytab :
	@type -t agede && agede ${ADMIN_SRC_DIR}/csi-driver-smb/${smb_krb5_user}.keytab.age \
	  > ${ADMIN_SRC_DIR}/csi-driver-smb/${smb_krb5_user}.keytab
	ansibash -u ${ADMIN_SRC_DIR}/csi-driver-smb/${smb_krb5_user}.keytab
	rm ${ADMIN_SRC_DIR}/csi-driver-smb/${smb_krb5_user}.keytab
csi-smb-creds :
	@type -t agede >/dev/null 2>&1 && \
	  ansibash sudo bash csi-driver-smb.sh smbSetCreds \
	    ${smb_krb5_user} $(shell agede ${ADMIN_SRC_DIR}/csi-driver-smb/svc-smb-rw.creds.age) ${smb_short} \
		  || echo "❌ FAILed to decrypt smb password"
csi-smb-krb-status : 
	ansibash -u ${ADMIN_SRC_DIR}/csi-driver-smb/csi-driver-smb.sh
	ansibash bash csi-driver-smb.sh krbTktStatus ${smb_krb5_user}

# Modes : service:group
mode := service 
csi-smb-host-mount :
	ansibash -u ${ADMIN_SRC_DIR}/csi-driver-smb/csi-driver-smb.sh
	ansibash sudo bash csi-driver-smb.sh mountCIFSkrb5 ${smb_krb5_user} ${mode}
csi-smb-host-test :
	ansibash -u ${ADMIN_SRC_DIR}/csi-driver-smb/csi-driver-smb.sh
	ansibash bash csi-driver-smb.sh verifyAccess 
csi-smb-host-unmount csi-smb-host-umount :
	ansibash -u ${ADMIN_SRC_DIR}/csi-driver-smb/csi-driver-smb.sh
	ansibash sudo bash csi-driver-smb.sh mountCIFSkrb5 ${smb_krb5_user} unmount

csi-smb-chart-prep : 
	rm ${ADMIN_SRC_DIR}/csi-driver-smb/helm.template.yaml || true
	bash ${ADMIN_SRC_DIR}/csi-driver-smb/csi-driver-smb.sh chartPrep

csi-smb-up : csi-smb-chart-prep
	bash ${ADMIN_SRC_DIR}/csi-driver-smb/csi-driver-smb.sh chartUp
csi-smb-get :
	bash ${ADMIN_SRC_DIR}/csi-driver-smb/csi-driver-smb.sh chartGet
csi-smb-down : 
	bash ${ADMIN_SRC_DIR}/csi-driver-smb/csi-driver-smb.sh chartDown

csi-smb-test-up : 
	bash ${ADMIN_SRC_DIR}/csi-driver-smb/csi-driver-smb.sh smbTest apply
csi-smb-test-get :
	bash ${ADMIN_SRC_DIR}/csi-driver-smb/csi-driver-smb.sh smbTestGet
csi-smb-test-down : 
	bash ${ADMIN_SRC_DIR}/csi-driver-smb/csi-driver-smb.sh smbTest delete

csi-local :
	bash ${ADMIN_SRC_DIR}/local-path-provisioner/local-path-provisioner.sh
csi-rook-up :
	bash ${ADMIN_SRC_DIR}/rook/rook.sh up
rbd := sdb__VERIFY_OR_MODIFY
## Reboot after rook teardown
csi-rook-down :
	bash ${ADMIN_SRC_DIR}/rook/rook.sh down
	ansibash -u ${ADMIN_SRC_DIR}/rook/rook.sh
	ansibash sudo bash ./rook.sh host_teardown
	ansibash 'sudo wipefs --all /dev/${rbd} && sudo dd if=/dev/zero of=/dev/${rbd} bs=1M count=10'


