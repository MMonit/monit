/*
 * Copyright (C) Tildeslash Ltd. All rights reserved.
 *
 * This program is free software: you can redistribute it and/or modify
 * it under the terms of the GNU Affero General Public License version 3.
 *
 * This program is distributed in the hope that it will be useful,
 * but WITHOUT ANY WARRANTY; without even the implied warranty of
 * MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
 * GNU General Public License for more details.
 *
 * You should have received a copy of the GNU Affero General Public License
 * along with this program.  If not, see <https://www.gnu.org/licenses/>.
 *
 * In addition, as a special exception, the copyright holders give
 * permission to link the code of portions of this program with the
 * OpenSSL library under certain conditions as described in each
 * individual source file, and distribute linked combinations
 * including the two.
 *
 * You must obey the GNU Affero General Public License in all respects
 * for all of the code used other than OpenSSL.
 */


%{
/* Turn off unreachable code warnings for the entire generated parser */
#if defined(__clang__) || defined(__GNUC__)
#pragma GCC diagnostic push
#pragma GCC diagnostic ignored "-Wunreachable-code"
#endif

/*
 * DESCRIPTION
 *   Simple context-free grammar for parsing the control file.
 *
 */

#include "config.h"

#ifdef HAVE_STDIO_H
#include <stdio.h>
#endif

#ifdef HAVE_STDLIB_H
#include <stdlib.h>
#endif

#ifdef HAVE_ERRNO_H
#include <errno.h>
#endif

#ifdef HAVE_CTYPE_H
#include <ctype.h>
#endif

#ifdef HAVE_PWD_H
#include <pwd.h>
#endif

#ifdef HAVE_GRP_H
#include <grp.h>
#endif

#ifdef HAVE_SYS_TYPES_H
#include <sys/types.h>
#endif

#ifdef HAVE_SYS_STAT_H
#include <sys/stat.h>
#endif

#ifdef HAVE_SYS_TIME_H
#include <sys/time.h>
#endif

#ifdef HAVE_TIME_H
#include <time.h>
#endif

#ifdef HAVE_SYS_SOCKET_H
#include <sys/socket.h>
#endif

#ifdef HAVE_ASM_PARAM_H
#include <asm/param.h>
#endif

#ifdef HAVE_STRING_H
#include <string.h>
#endif

#ifdef HAVE_STRINGS_H
#include <strings.h>
#endif

#ifdef HAVE_NETDB_H
#include <netdb.h>
#endif

#ifdef HAVE_SYSLOG_H
#include <syslog.h>
#endif

#ifdef HAVE_NETINET_IN_SYSTM_H
#include <netinet/in_systm.h>
#endif

#ifdef HAVE_NETINET_IN_H
#include <netinet/in.h>
#endif

#ifdef HAVE_NETINET_IP_H
#include <netinet/ip.h>
#endif

#ifdef HAVE_NETINET_IP_ICMP_H
#include <netinet/ip_icmp.h>
#endif

#ifdef HAVE_REGEX_H
#include <regex.h>
#endif

#ifdef HAVE_UNISTD_H
#include <unistd.h>
#endif

#ifdef HAVE_OPENSSL
#include <openssl/ssl.h>
#endif

#include "monit.h"
#include "event.h"
#include "service.h"
#include "protocol.h"
#include "engine.h"
#include "alert.h"
#include "device.h"
#include "processor.h"
#include "md5.h"
#include "sha1.h"
#include "sha256.h"
#include "checksum.h"
#include "ProcessTree.h"
#include "process_sysdep.h"

// libmonit
#include "system/Time.h"
#include "io/File.h"
#include "util/Str.h"
#include "thread/Thread.h"
#include "net/URL.h"


/* ------------------------------------------------------------- Definitions */


struct precedence_t {
        bool daemon;
        bool logfile;
        bool pidfile;
        bool idfile;
        bool statefile;
};

struct rate_t {
        unsigned int count;
        unsigned int cycles;
};

/* yacc interface */
void  yyerror(const char *,...) __attribute__((format (printf, 1, 2)));
void  yyerror2(const char *,...) __attribute__((format (printf, 1, 2)));
void  yywarning(const char *,...) __attribute__((format (printf, 1, 2)));
void  yywarning2(const char *,...) __attribute__((format (printf, 1, 2)));
void  yyutf8(const char *);

/* lexer interface */
int yylex(void);
extern FILE *yyin;
extern int lineno;
extern char *yytext;
extern char *currentfile;
extern int buffer_stack_ptr;
char *yyfile(const char *);
void yyfile_free(void);

/* Local variables */
static int cfg_errflag = 0;
static bool readingsecret = false;
static int argumentlineno = 0;
static Service_T tail = NULL;
static Service_T current = NULL;
static Request_T urlrequest = NULL;
static command_t command = NULL;
static command_t command1 = NULL;
static command_t command2 = NULL;
static Service_T depend_list = NULL;
static struct Uid_T uidset = {};
static struct Gid_T gidset = {};
static struct Pid_T pidset = {};
static struct Pid_T ppidset = {};
static struct FsFlag_T fsflagset = {};
static struct NonExist_T nonexistset = {};
static struct Exist_T existset = {};
static struct Status_T statusset = {};
static struct Perm_T permset = {};
static struct Size_T sizeset = {};
static struct NLink_T nlinkset = {};
static struct Uptime_T uptimeset = {};
static struct ResponseTime_T responsetimeset = {};
static struct LinkStatus_T linkstatusset = {};
static struct LinkError_T linkerrorset = {};
static struct LinkSpeed_T linkspeedset = {};
static struct LinkSaturation_T linksaturationset = {};
static struct Bandwidth_T bandwidthset = {};
static struct Match_T matchset = {};
static struct Icmp_T icmpset = {};
static struct Mail_T mailset = {};
static struct SslOptions_T sslset = {};
static bool starttls = false;
static struct Port_T portset = {};
static bool protocolset = false;
static bool certificatevalidset = false;
static struct MailServer_T mailserverset = {};
static struct Mmonit_T mmonitset = {};
static struct FileSystem_T filesystemset = {};
static struct Resource_T resourceset = {};
static struct Checksum_T checksumset = {};
static struct Timestamp_T timestampset = {};
static struct ActionRate_T actionrateset = {};
static struct precedence_t ihp = {false, false, false, false, false};
static struct rate_t rate = {1, 1};
static struct rate_t rate1 = {1, 1};
static struct rate_t rate2 = {1, 1};
static char * htpasswd_file = NULL;
static unsigned int repeat = 0;
static unsigned int repeat1 = 0;
static unsigned int repeat2 = 0;
static unsigned int timeout = 0;
static Digest_Type digesttype = Digest_Cleartext;

#define BITMAP_MAX (sizeof(long long) * 8)


/* -------------------------------------------------------------- Prototypes */

static void  preparse(void);
static void  postparse(void);
static bool _parseOutgoingAddress(char *ip, Outgoing_T *outgoing);
static Mail_T addrecipient(Mail_T, char *);
static void  addmail(Mail_T, Mail_T, Mail_T *);
static Service_T createservice(Service_Type, char *, char *, State_Type (*)(Service_T));
static void  addservice(Service_T);
static void  adddependant(char *);
static void  addservicegroup(char *);
static void  addhostgroup(char *name);
static void  addport(Port_T *, Port_T);
static void  addhttpheader(Port_T, char *);
static void  addresource(Resource_T);
static void  addtimestamp(Timestamp_T);
static void  addactionrate(ActionRate_T);
static void  addsize(Size_T);
static void  addnlink(NLink_T);
static void  adduptime(Uptime_T);
static void  addpid(Pid_T);
static void  addppid(Pid_T);
static void  addfsflag(FsFlag_T);
static void  addnonexist(NonExist_T);
static void  addexist(Exist_T);
static void  addlinkstatus(Service_T, LinkStatus_T);
static void  addlinkerror(Service_T, LinkError_T);
static void  addlinkspeed(Service_T, LinkSpeed_T);
static void  addlinksaturation(Service_T, LinkSaturation_T);
static void  addbandwidth(Bandwidth_T *, Bandwidth_T);
static void  addfilesystem(FileSystem_T);
static void  addicmp(Icmp_T);
static void  addgeneric(Port_T, char*, char*);
static void  addcommand(int, unsigned);
static void  addargument(char *);
static void  addmmonit(Mmonit_T);
static void  addmailserver(MailServer_T);
static bool addcredentials(char *, char *, Digest_Type, bool);
#ifdef HAVE_LIBPAM
static void  addpamauth(char *, int);
#endif
static void  addhtpasswdentry(char *, char *, Digest_Type);
static uid_t get_uid(char *, uid_t);
static gid_t get_gid(char *, gid_t);
static void  addchecksum(Checksum_T);
static void  addperm(Perm_T);
static void  addmatch(Match_T, int, int);
static void  addmatchpath(Match_T, Action_Type);
static void  addoutputchange(bool, Action_Type, Action_Type);
static void  addstatus(Status_T);
static void  adduid(Uid_T *, const char *, Uid_T);
static void  addgid(Gid_T);
static void  addeuid(uid_t);
static void  addegid(gid_t);
static void  addeventaction(EventAction_T *, Action_Type, Action_Type);
static void  prepare_urlrequest(URL_T U);
static void  seturlrequest(int, char *);
static void  setlogfile(char *);
static void  setpidfile(char *);
static void  setidfile(char *);
static void  setstatefile(char *);
static void  reset_sslset(void);
static void  reset_mailset(void);
static void  reset_mailserverset(void);
static void  reset_mmonitset(void);
static void  reset_portset(void);
static void  reset_resourceset(void);
static void  reset_timestampset(void);
static void  reset_actionrateset(void);
static void  reset_sizeset(void);
static void  reset_nlinkset(void);
static void  reset_uptimeset(void);
static void  reset_responsetimeset(void);
static void  reset_pidset(void);
static void  reset_ppidset(void);
static void  reset_fsflagset(void);
static void  reset_nonexistset(void);
static void  reset_existset(void);
static void  reset_linkstatusset(void);
static void  reset_linkerrorset(void);
static void  reset_linkspeedset(void);
static void  reset_linksaturationset(void);
static void  reset_bandwidthset(void);
static void  reset_checksumset(void);
static void  reset_permset(void);
static void  reset_uidset(void);
static void  reset_gidset(void);
static void  reset_statusset(void);
static void  reset_filesystemset(void);
static void  reset_icmpset(void);
static void  reset_rateset(struct rate_t *);
static void  check_name(char *);
static int   check_perm(int);
static void  check_exec(char *);
static int   cleanup_hash_string(char *);
static void  check_depend(void);
static void  setsyslog(char *);
static command_t copycommand(command_t);
static int verifyMaxForward(int);
static void _setPEM(char **store, char *path, const char *description, bool isFile);
static void _setSSLOptions(SslOptions_T options);
#ifdef HAVE_OPENSSL
static void _setSSLVersion(short version);
#endif
static void _unsetSSLVersion(short version);
static void addsecurityattribute(char *, StringOperator_Type, Action_Type, Action_Type);
static void addfiledescriptors(Operator_Type, bool, long long, float, Action_Type, Action_Type);
static void _sanityCheckEveryStatement(Service_T s);
static void _sanityCheckProtocol(void);
static Hash_Type _checksumType(char *checksum, Hash_Type expected);
static void _setCertificateChecksum(char *checksum, Hash_Type expected);
static void _setRsaKeyChecksum(char *checksum, Hash_Type expected);

static void  yydeprecated(const char *s, ...) __attribute__((format (printf, 1, 2)));

// For debug purpose only
#ifdef HAVE_YYDEBUG
int yydebug = 1;
#endif

%}

%locations

%code requires {
        typedef struct YYLTYPE {
                int line;
                const char *file;
        } YYLTYPE;
        #define YYLTYPE_IS_DECLARED 1
        #define YYLTYPE_IS_TRIVIAL 0
        #define YYLOCATION_PRINT(File, Loc) fprintf(File, "%s:%d", (Loc)->file, (Loc)->line)
}

%code {
        static YYLTYPE yyruleloc;
        #define YYLLOC_DEFAULT(Current, Rhs, N) do { (Current) = YYRHSLOC(Rhs, (N) ? 1 : 0); yyruleloc = (Current); } while (0)
}

%union {
        URL_T     url;
        Address_T address;
        Mail_T    mail;
        float     real;
        int       number;
        int64_t   number64;
        char     *string;
}

%token IF ELSE THEN FAILED
%token SET LOG LOGFILE FACILITY DAEMON SYSLOG MAILSERVER HTTPD ALLOW REJECTOPT ADDRESS INIT TERMINAL BATCH
%token READONLY CLEARTEXT MD5HASH SHA1HASH SHA256HASH CRYPT DELAY
%token PEMFILE PEMKEY PEMCHAIN ENABLE DISABLE SSLTOKEN CIPHER CLIENTPEMFILE ALLOWSELFCERTIFICATION SELFSIGNED VERIFY CERTIFICATE CACERTIFICATEFILE CACERTIFICATEPATH VALID
%token INTERFACE LINK PACKET BYTEIN BYTEOUT PACKETIN PACKETOUT SPEED SATURATION UPLOAD DOWNLOAD TOTAL UP DOWN ERRORS
%token IDFILE STATEFILE SEND EXPECT CYCLE COUNT REMINDER REPEAT
%token LIMITS SENDEXPECTBUFFER EXPECTBUFFER FILECONTENTBUFFER HTTPCONTENTBUFFER PROGRAMOUTPUT NETWORKTIMEOUT PROGRAMTIMEOUT STARTTIMEOUT STOPTIMEOUT RESTARTTIMEOUT EXECTIMEOUT SHUTDOWNTIMEOUT
%token PIDFILE START STOP PATHTOK RSAKEY
%token ARGEND
%token HOST HOSTNAME PORT IPV4 IPV6 TYPE UDP TCP TCPSSL PROTOCOL CONNECTION
%token ALERT NOALERT MAILFORMAT MAILFROM MAILREPLYTO UNIXSOCKET SIGNATURE
%token TIMEOUT RETRY RESTART CHECKSUM EVERY NOTEVERY
%token DEFAULT HTTP HTTPS APACHESTATUS FTP SMTP SMTPS POP POPS IMAP IMAPS CLAMAV NNTP NTP3 MYSQL MYSQLS DNS WEBSOCKET MQTT
%token SSH DWP LDAP2 LDAP3 RDATE RSYNC TNS PGSQL POSTFIXPOLICY SIP LMTP GPS RADIUS MEMCACHE REDIS MONGODB SIEVE SPAMASSASSIN FAIL2BAN
%token <string> STRING PATH MAILADDR ATWORD MAILSUBJECT
%token <string> MAILBODY SERVICENAME STRINGNAME HOSTGROUPNAME
%token <number> NUMBER PERCENT LOGLIMIT CLOSELIMIT DNSLIMIT KEEPALIVELIMIT
%token <number> REPLYLIMIT REQUESTLIMIT STARTLIMIT WAITLIMIT GRACEFULLIMIT
%token <number> CLEANUPLIMIT
%token <real> REAL
%token CHECKPROC CHECKFILESYS CHECKFILE CHECKDIR CHECKHOST CHECKSYSTEM CHECKFIFO CHECKPROGRAM CHECKNET
%token THREADS CHILDREN METHOD GET HEAD STATUS ORIGIN VERSIONOPT READ WRITE OPERATION SERVICETIME DISK
%token RESOURCE MEMORY TOTALMEMORY LOADAVG1 LOADAVG5 LOADAVG15 SWAP
%token MODE ACTIVE PASSIVE MANUAL ONREBOOT NOSTART LASTSTATE
%token CORE CPU TOTALCPU CPUUSER CPUSYSTEM CPUWAIT CPUNICE CPUHARDIRQ CPUSOFTIRQ CPUSTEAL CPUGUEST CPUGUESTNICE
%token GROUP REQUEST DEPENDS BASEDIR SLOT EVENTQUEUE SECRET HOSTHEADER HTTPHEADERS HOSTGROUPS
%token UID EUID GID MMONIT INSTANCE USERNAME PASSWORD DATABASE
%token TIME ATIME CTIME MTIME CHANGED MILLISECOND SECOND MINUTE HOUR DAY MONTH 
%token SSLV2 SSLV3 TLSV1 TLSV11 TLSV12 TLSV13 CERTMD5 AUTO
%token NOSSLV2 NOSSLV3 NOTLSV1 NOTLSV11 NOTLSV12 NOTLSV13
%token BYTE KILOBYTE MEGABYTE GIGABYTE
%token INODE SPACE TFREE PERMISSION SIZE NOT IGNORE ACTION UPTIME RESPONSETIME
%token REGEXMATCH REGEXNOMATCH
%token EXEC UNMONITOR PING PING4 PING6 ICMP ICMPECHO NONEXIST EXIST INVALID DATA RECOVERED PASSED SUCCEEDED
%token URL CONTENT PID PPID FSFLAG
%token REGISTER CREDENTIALS
%token <url> URLOBJECT
%token <string> TARGET TIMESPEC HTTPHEADER
%token <number> MAXFORWARD
%token FIPS
%token SECURITY ATTRIBUTE
%token FILEDESCRIPTORS
%token HARDLINK
%token PAGEIN PAGEOUT

%left GREATER GREATEROREQUAL LESS LESSOREQUAL EQUAL NOTEQUAL


%%
cfgfile         : /* EMPTY */
                | statement_list
                ;

statement_list  : statement
                | statement_list statement
                ;

statement       : setalert
                | setssl
                | setdaemon
                | setterminal
                | setlog
                | seteventqueue
                | setmmonits
                | setmailservers
                | setmailformat
                | sethttpd
                | setpid
                | setidfile
                | setstatefile
                | setexpectbuffer
                | setinit
                | setlimits
                | setonreboot
                | setfips
                | service {
                        addservice(current);
                        current = NULL;
                  }
                ;

service         : checkproc optproclist
                | checkfile optfilelist
                | checkfilesys optfilesyslist
                | checkdir optdirlist
                | checkhost opthostlist
                | checksystem optsystemlist
                | checkfifo optfifolist
                | checkprogram optprogramlist
                | checknet optnetlist
                ;

optproclist     : /* EMPTY */
                | optproclist optproc
                ;

optproc         : start
                | stop
                | restart
                | exist
                | pid
                | ppid
                | uid
                | euid
                | secattr
                | filedescriptorsprocess
                | filedescriptorsprocesstotal
                | gid
                | uptime
                | connection
                | connectionurl
                | connectionunix
                | actionrate
                | alert
                | every
                | mode
                | onreboot
                | group
                | depend
                | resourceprocess
                ;

optfilelist      : /* EMPTY */
                | optfilelist optfile
                ;

optfile         : start
                | stop
                | restart
                | exist
                | timestamp
                | actionrate
                | every
                | alert
                | permission
                | uid
                | gid
                | checksum
                | size
                | hardlink
                | match
                | mode
                | onreboot
                | group
                | depend
                ;

optfilesyslist  : /* EMPTY */
                | optfilesyslist optfilesys
                ;

optfilesys      : start
                | stop
                | restart
                | exist
                | actionrate
                | every
                | alert
                | permission
                | uid
                | gid
                | mode
                | onreboot
                | group
                | depend
                | inode
                | space
                | read
                | write
                | servicetime
                | fsflag
                ;

optdirlist      : /* EMPTY */
                | optdirlist optdir
                ;

optdir          : start
                | stop
                | restart
                | exist
                | timestamp
                | actionrate
                | every
                | alert
                | permission
                | uid
                | gid
                | hardlink
                | mode
                | onreboot
                | group
                | depend
                ;

opthostlist     : /* EMPTY */
                | opthostlist opthost
                ;

opthost         : start
                | stop
                | restart
                | connection
                | connectionurl
                | icmp
                | actionrate
                | alert
                | every
                | mode
                | onreboot
                | group
                | depend
                ;

optnetlist      : /* EMPTY */
                | optnetlist optnet
                ;

optnet          : start
                | stop
                | restart
                | linkstatus
                | linkerror
                | linkspeed
                | linksaturation
                | upload
                | download
                | actionrate
                | every
                | mode
                | onreboot
                | alert
                | group
                | depend
                ;

optsystemlist   : /* EMPTY */
                | optsystemlist optsystem
                ;

optsystem       : start
                | stop
                | restart
                | actionrate
                | alert
                | every
                | mode
                | onreboot
                | group
                | depend
                | resourcesystem
                | uptime
                | filedescriptorssystem
                ;

optfifolist     : /* EMPTY */
                | optfifolist optfifo
                ;

optfifo         : start
                | stop
                | restart
                | exist
                | timestamp
                | actionrate
                | every
                | alert
                | permission
                | uid
                | gid
                | hardlink
                | mode
                | onreboot
                | group
                | depend
                ;

optprogramlist  : /* EMPTY */
                | optprogramlist optprogram
                ;

optprogram      : start
                | stop
                | restart
                | actionrate
                | alert
                | every
                | mode
                | onreboot
                | group
                | depend
                | statusvalue
                | programmatch
                ;

setalert        : SET alertmail formatlist reminder {
                        EventSet_setAll(&mailset.events);
                        addmail($<mail>2, &mailset, &Run.maillist);
                  }
                | SET alertmail '{' eventoptionlist '}' formatlist reminder {
                        addmail($<mail>2, &mailset, &Run.maillist);
                  }
                | SET alertmail NOT '{' eventoptionlist '}' formatlist reminder {
                        EventSet_negate(&mailset.events);
                        addmail($<mail>2, &mailset, &Run.maillist);
                  }
                ;

setdaemon       : SET DAEMON NUMBER startdelay {
                        if (! (Run.flags & Run_Daemon) || ihp.daemon) {
                                ihp.daemon   = true;
                                Run.flags    |= Run_Daemon;
                                if (($3 < 1) || ($3 > Time_Hour)) {
                                        yyerror2("Invalid Poll time seconds. Valid range is [1..%d]", Time_Hour);
                                }
                                Run.polltime   = $3;
                                Run.startdelay = $<number>4;
                        }
                  }
                ;

setterminal     : SET TERMINAL BATCH {
                        Run.flags |= Run_Batch;
                  }
                ;

startdelay      : /* EMPTY */ {
                        $<number>$ = 0;
                  }
                | START DELAY NUMBER {
                        $<number>$ = $3;
                  }
                ;

setinit         : SET INIT {
                        Run.flags |= Run_Foreground;
                  }
                ;

setonreboot     : SET ONREBOOT START {
                        Run.onreboot = Onreboot_Start;
                  }
                | SET ONREBOOT NOSTART {
                        Run.onreboot = Onreboot_Nostart;
                  }
                | SET ONREBOOT LASTSTATE {
                        Run.onreboot = Onreboot_Laststate;
                  }
                ;

setexpectbuffer : SET EXPECTBUFFER NUMBER unit {
                        yydeprecated("'set expectbuffer' is deprecated, use 'set limits { sendExpectBuffer: ... }' instead");
                        Run.limits.sendExpectBuffer = $3 * $<number>4;
                  }
                ;

setlimits       : SET LIMITS '{' limitlist '}'
                ;

limitlist       : /* EMPTY */
                | limitlist limit optcomma
                ;

optcomma        : /* EMPTY */
                | ','
                ;

limit           : SENDEXPECTBUFFER ':' NUMBER unit {
                        if ($3 <= 0) {
                                yyerror2("The sendExpectBuffer value must be > 0");
                        } else {
                                long long value = $3 * $<number64>4;
                                if (value > INT_MAX)
                                        yyerror2("The sendExpectBuffer value must be <= %d", INT_MAX);
                                else
                                        Run.limits.sendExpectBuffer = $3 * $<number>4;
                        }
                  }
                | FILECONTENTBUFFER ':' NUMBER unit {
                        if ($3 <= 0) {
                                yyerror2("The fileContentBuffer value must be > 0");
                        } else {
                                long long value = $3 * $<number64>4;
                                if (value > INT_MAX)
                                        yyerror2("The fileContentBuffer value must be <= %d", INT_MAX);
                                else
                                        Run.limits.fileContentBuffer = (size_t)value;
                        }
                  }
                | HTTPCONTENTBUFFER ':' NUMBER unit {
                        if ($3 <= 0) {
                                yyerror2("The httpContentBuffer value must be > 0");
                        } else {
                                long long value = $3 * $<number64>4;
                                if (value > INT_MAX)
                                        yyerror2("The httpContentBuffer value must be <= %d", INT_MAX);
                                else
                                        Run.limits.httpContentBuffer = $3 * $<number>4;
                        }
                  }
                | PROGRAMOUTPUT ':' NUMBER unit {
                        if ($3 <= 0) {
                                yyerror2("The programOutput value must be > 0");
                        } else {
                                long long value = $3 * $<number64>4;
                                if (value > INT_MAX)
                                        yyerror2("The programOutput value must be <= %d", INT_MAX);
                                else
                                        Run.limits.programOutput = $3 * $<number>4;
                        }
                  }
                | NETWORKTIMEOUT ':' NUMBER MILLISECOND {
                        if ($3 <= 0)
                                yyerror2("The networkTimeout value must be > 0");
                        else
                                Run.limits.networkTimeout = $3;
                  }
                | NETWORKTIMEOUT ':' NUMBER SECOND {
                        if ($3 <= 0)
                                yyerror2("The networkTimeout value must be > 0");
                        else
                                Run.limits.networkTimeout = $3 * 1000;
                  }
                | PROGRAMTIMEOUT ':' NUMBER MILLISECOND {
                        if ($3 <= 0)
                                yyerror2("The programTimeout value must be > 0");
                        else
                                Run.limits.programTimeout = $3;
                  }
                | PROGRAMTIMEOUT ':' NUMBER SECOND {
                        if ($3 <= 0)
                                yyerror2("The programTimeout value must be > 0");
                        else
                                Run.limits.programTimeout = $3 * 1000;
                  }
                | STOPTIMEOUT ':' NUMBER MILLISECOND {
                        if ($3 <= 0)
                                yyerror2("The stopTimeout value must be > 0");
                        else
                                Run.limits.stopTimeout = $3;
                  }
                | STOPTIMEOUT ':' NUMBER SECOND {
                        if ($3 <= 0)
                                yyerror2("The stopTimeout value must be > 0");
                        else
                                Run.limits.stopTimeout = $3 * 1000;
                  }
                | STARTTIMEOUT ':' NUMBER MILLISECOND {
                        if ($3 <= 0)
                                yyerror2("The startTimeout value must be > 0");
                        else
                                Run.limits.startTimeout = $3;
                  }
                | STARTTIMEOUT ':' NUMBER SECOND {
                        if ($3 <= 0)
                                yyerror2("The startTimeout value must be > 0");
                        else
                                Run.limits.startTimeout = $3 * 1000;
                  }
                | RESTARTTIMEOUT ':' NUMBER MILLISECOND {
                        if ($3 <= 0)
                                yyerror2("The restartTimeout value must be > 0");
                        else
                                Run.limits.restartTimeout = $3;
                  }
                | RESTARTTIMEOUT ':' NUMBER SECOND {
                        if ($3 <= 0)
                                yyerror2("The restartTimeout value must be > 0");
                        else
                                Run.limits.restartTimeout = $3 * 1000;
                  }
                | EXECTIMEOUT ':' NUMBER MILLISECOND {
                        if ($3 <= 0)
                                yyerror2("The execTimeout value must be > 0");
                        else
                                Run.limits.execTimeout = $3;
                  }
                | EXECTIMEOUT ':' NUMBER SECOND {
                        if ($3 <= 0)
                                yyerror2("The execTimeout value must be > 0");
                        else
                                Run.limits.execTimeout = $3 * 1000;
                  }
                | SHUTDOWNTIMEOUT ':' NUMBER MILLISECOND {
                        if ($3 < LIMIT_SHUTDOWNTIMEOUT_MIN || $3 > LIMIT_SHUTDOWNTIMEOUT_MAX)
                                yyerror2("The shutdownTimeout value must be between %d and %d seconds", LIMIT_SHUTDOWNTIMEOUT_MIN / 1000, LIMIT_SHUTDOWNTIMEOUT_MAX / 1000);
                        else
                                Run.limits.shutdownTimeout = $3;
                  }
                | SHUTDOWNTIMEOUT ':' NUMBER SECOND {
                        long long value = $3 * 1000LL;
                        if (value < LIMIT_SHUTDOWNTIMEOUT_MIN || value > LIMIT_SHUTDOWNTIMEOUT_MAX)
                                yyerror2("The shutdownTimeout value must be between %d and %d seconds", LIMIT_SHUTDOWNTIMEOUT_MIN / 1000, LIMIT_SHUTDOWNTIMEOUT_MAX / 1000);
                        else
                                Run.limits.shutdownTimeout = (int)value;
                  }
                ;

setfips         : SET FIPS {
                        Run.flags |= Run_FipsEnabled;
                  }
                ;

setlog          : SET logtoken PATH   {
                        struct stat sb;
                        if (! Run.files.log || ihp.logfile) {
                                ihp.logfile = true;
                                setlogfile($3);
                                Run.flags |= Run_Log;
                                if (stat(Run.files.log, &sb) == -1) {
                                        if (errno == ENOENT) {
                                                // Regular file doesn't exist yet, will be created by Monit later => reset the syslog flag
                                                Run.flags &= ~Run_UseSyslog;
                                        } else {
                                                yywarning2("Can't get information about the log file '%s' -- %s", Run.files.log, STRERROR);
                                        }
                                } else if (sb.st_mode & S_IFREG) {
                                        // Regular file, exists already => reset the syslog flag
                                        Run.flags &= ~Run_UseSyslog;
                                } else {
                                        // The log file is not regular file (e.g. device) => set syslog flag to disable the "View Logfile" functionality in the HTTP API
                                        Run.flags |= Run_UseSyslog;
                                }
                        } else {
                                FREE($3);
                        }
                  }
                | SET logtoken SYSLOG {
                        setsyslog(NULL);
                  }
                | SET logtoken SYSLOG FACILITY STRING {
                        setsyslog($5);
                        FREE($5);
                  }
                ;

logtoken        : LOG
                | LOGFILE {
                        yydeprecated("'set logfile' is deprecated, use 'set log' instead");
                  }
                ;

seteventqueue   : SET EVENTQUEUE BASEDIR PATH {
                        FREE(Run.eventlist_dir);
                        Run.eventlist_dir = $4;
                  }
                | SET EVENTQUEUE BASEDIR PATH SLOT NUMBER {
                        FREE(Run.eventlist_dir);
                        Run.eventlist_dir = $4;
                        Run.eventlist_slots = $6;
                  }
                | SET EVENTQUEUE SLOT NUMBER {
                        FREE(Run.eventlist_dir);
                        Run.eventlist_dir = Str_dup(MYEVENTLISTBASE);
                        Run.eventlist_slots = $4;
                  }
                ;

setidfile       : SET IDFILE PATH {
                        if (! Run.files.id || ihp.idfile) {
                                ihp.idfile = true;
                                setidfile($3);
                        } else {
                                FREE($3);
                        }
                  }
                ;

setstatefile    : SET STATEFILE PATH {
                        if (! Run.files.state || ihp.statefile) {
                                ihp.statefile = true;
                                setstatefile($3);
                        } else {
                                FREE($3);
                        }
                  }
                ;

setpid          : SET PIDFILE PATH {
                        if (! Run.files.pidfile || ihp.pidfile) {
                                ihp.pidfile = true;
                                setpidfile($3);
                        } else {
                                FREE($3);
                        }
                  }
                ;

setmmonits      : SET MMONIT mmonitlist
                ;

mmonitlist      : mmonit credentials
                | mmonitlist mmonit credentials
                ;

mmonit          : URLOBJECT mmonitoptlist {
                        mmonitset.url = $<url>1;
                        addmmonit(&mmonitset);
                  }
                ;

mmonitoptlist : /* EMPTY */
                | mmonitoptlist mmonitopt
                ;

mmonitopt       : TIMEOUT NUMBER SECOND {
                        if ($<number>2 <= 0)
                                yyerror2("The timeout value must be > 0");
                        else
                                mmonitset.timeout = $<number>2 * 1000; // net timeout is in milliseconds internally
                  }
                | ssl
                | sslchecksum
                | sslversion
                | certmd5
                | hostgroups
                ;

credentials     : /* EMPTY */
                | REGISTER CREDENTIALS {
                        Run.flags &= ~Run_MmonitCredentials;
                  }
                ;

setssl          : SET SSLTOKEN '{' ssloptionlist '}' {
                        _setSSLOptions(&(Run.ssl));
                  }
                ;

ssl             : SSLTOKEN {
                        sslset.flags = SSL_Enabled;
                  }
                | SSLTOKEN '{' ssloptionlist '}'
                ;

ssloptionlist   : /* EMPTY */
                | ssloptionlist ssloption optcomma
                | ssloptionlist sslversions
                ;

sslversions     : VERSIONOPT ':' sslversionlist {
                        sslset.flags = SSL_Enabled;
                  }
                ;

ssloption       : VERIFY ':' ENABLE {
                        sslset.flags = SSL_Enabled;
                        sslset.verify = true;
                  }
                | VERIFY ':' DISABLE {
                        sslset.flags = SSL_Enabled;
                        sslset.verify = false;
                  }
                | SELFSIGNED ':' ALLOW {
                        sslset.flags = SSL_Enabled;
                        sslset.allowSelfSigned = true;
                  }
                | SELFSIGNED ':' REJECTOPT {
                        sslset.flags = SSL_Enabled;
                        sslset.allowSelfSigned = false;
                  }
                | CIPHER ':' STRING {
                        FREE(sslset.ciphers);
                        sslset.ciphers = $<string>3;
                  }
                | PEMFILE ':' PATH {
                        _setPEM(&(sslset.pemfile), $3, "SSL server PEM file", true);
                  }
                | PEMCHAIN ':' PATH {
                        _setPEM(&(sslset.pemchain), $3, "SSL certificate chain PEM file", true);
                  }
                | PEMKEY ':' PATH {
                        _setPEM(&(sslset.pemkey), $3, "SSL server private key PEM file", true);
                  }
                | CLIENTPEMFILE ':' PATH {
                        _setPEM(&(sslset.clientpemfile), $3, "SSL client PEM file", true);
                  }
                | CACERTIFICATEFILE ':' PATH {
                        _setPEM(&(sslset.CACertificateFile), $3, "SSL CA certificates file", true);
                  }
                | CACERTIFICATEPATH ':' PATH {
                        _setPEM(&(sslset.CACertificatePath), $3, "SSL CA certificates directory", false);
                  }
                ;

sslexpire       : CERTIFICATE VALID expireoperator NUMBER DAY {
                        sslset.flags = SSL_Enabled;
                        if (certificatevalidset) {
                                yyerror2("The test has more than one 'certificate valid'");
                        } else {
                                portset.target.net.ssl.certificate.minimumDays = $<number>4;
                                certificatevalidset = true;
                        }
                  }
                ;

expireoperator  : /* EMPTY */
                | GREATER
                ;

sslchecksum     : CERTIFICATE CHECKSUM checksumoperator STRING {
                        sslset.flags = SSL_Enabled;
                        _setCertificateChecksum($<string>4, Hash_Unknown);
                  }
                | CERTIFICATE CHECKSUM MD5HASH checksumoperator STRING {
                        sslset.flags = SSL_Enabled;
                        _setCertificateChecksum($<string>5, Hash_Md5);
                  }
                | CERTIFICATE CHECKSUM SHA1HASH checksumoperator STRING {
                        sslset.flags = SSL_Enabled;
                        _setCertificateChecksum($<string>5, Hash_Sha1);
                  }
                ;

checksumoperator : /* EMPTY */
                 | EQUAL
                 ;

sslversionlist  : /* EMPTY */
                | sslversionlist sslversion optcomma
                ;

sslversion      : SSLV2 {
#if defined OPENSSL_NO_SSL2 || ! defined HAVE_SSLV2 || ! defined HAVE_OPENSSL
                        yyerror2("Your SSL Library does not support SSL version 2");
#else
                        yydeprecated("'sslv2' is deprecated and insecure, use 'tlsv1.2' or later instead");
                        _setSSLVersion(SSL_V2);
#endif
                  }
                | NOSSLV2 {
                        _unsetSSLVersion(SSL_V2);
                  }
                | SSLV3 {
#if defined OPENSSL_NO_SSL3 || ! defined HAVE_OPENSSL
                        yyerror2("Your SSL Library does not support SSL version 3");
#else
                        yydeprecated("'sslv3' is deprecated and insecure, use 'tlsv1.2' or later instead");
                        _setSSLVersion(SSL_V3);
#endif
                  }
                | NOSSLV3 {
                        _unsetSSLVersion(SSL_V3);
                  }
                | TLSV1 {
#if defined OPENSSL_NO_TLS1_METHOD || ! defined HAVE_OPENSSL
                        yyerror2("Your SSL Library does not support TLS version 1.0");
#else
                        _setSSLVersion(SSL_TLSV1);
#endif
                  }
                | NOTLSV1 {
                        _unsetSSLVersion(SSL_TLSV1);
                  }
                | TLSV11 {
#if defined OPENSSL_NO_TLS1_1_METHOD || ! defined HAVE_TLSV1_1 || ! defined HAVE_OPENSSL
                        yyerror2("Your SSL Library does not support TLS version 1.1");
#else
                        _setSSLVersion(SSL_TLSV11);
#endif
                }
                | NOTLSV11 {
                        _unsetSSLVersion(SSL_TLSV11);
                  }
                | TLSV12 {
#if defined OPENSSL_NO_TLS1_2_METHOD || ! defined HAVE_TLSV1_2 || ! defined HAVE_OPENSSL
                        yyerror2("Your SSL Library does not support TLS version 1.2");
#else
                        _setSSLVersion(SSL_TLSV12);
#endif
                }
                | NOTLSV12 {
                        _unsetSSLVersion(SSL_TLSV12);
                  }
                | TLSV13 {
#if defined OPENSSL_NO_TLS1_3_METHOD || ! defined HAVE_TLSV1_3 || ! defined HAVE_OPENSSL
                        yyerror2("Your SSL Library does not support TLS version 1.3");
#else
                        _setSSLVersion(SSL_TLSV13);
#endif
                }
                | NOTLSV13 {
                        _unsetSSLVersion(SSL_TLSV13);
                  }
                | AUTO {
                        // Enable just TLS 1.2 and 1.3 by default
#if ! defined OPENSSL_NO_TLS1_2_METHOD && defined HAVE_TLSV1_2 && defined HAVE_OPENSSL
                        _setSSLVersion(SSL_TLSV12);
#endif
#if ! defined OPENSSL_NO_TLS1_3_METHOD && defined HAVE_TLSV1_3 && defined HAVE_OPENSSL
                        _setSSLVersion(SSL_TLSV13);
#endif
                  }
                ;

certmd5         : CERTMD5 STRING { // Backward compatibility
                        yydeprecated("'certmd5' is deprecated, use 'certificate checksum' with SHA1 instead");
                        sslset.flags = SSL_Enabled;
                        _setCertificateChecksum($<string>2, Hash_Md5);
                  }
                ;

setmailservers  : SET MAILSERVER mailserverlist nettimeout hostname {
                        Run.mailserver_timeout = $<number>4;
                        FREE(Run.mail_hostname);
                        Run.mail_hostname = $<string>5;
                  }
                ;

setmailformat   : SET MAILFORMAT '{' formatoptionlist '}' {
                        if (Run.MailFormat.from) {
                                yyerror2("The control file has more than one 'set mail-format'");
                                Address_free(&Run.MailFormat.from);
                                if (Run.MailFormat.replyto)
                                        Address_free(&Run.MailFormat.replyto);
                                FREE(Run.MailFormat.subject);
                                FREE(Run.MailFormat.message);
                        }
                        if (mailset.from) {
                                Run.MailFormat.from = mailset.from;
                        } else {
                                Run.MailFormat.from = Address_new();
                                Run.MailFormat.from->address = Str_dup(ALERT_FROM);
                        }
                        if (mailset.replyto)
                                Run.MailFormat.replyto = mailset.replyto;
                        Run.MailFormat.subject = mailset.subject ?  mailset.subject : Str_dup(ALERT_SUBJECT);
                        Run.MailFormat.message = mailset.message ?  mailset.message : Str_dup(ALERT_MESSAGE);
                        reset_mailset();
                  }
                ;

mailserverlist  : mailserver
                | mailserverlist mailserver
                | mailserverlist ',' mailserver
                ;

mailserver      : STRING mailserveroptlist {
                        mailserverset.host = $1;
                        mailserverset.port = PORT_SMTP;
                        addmailserver(&mailserverset);
                  }
                | STRING PORT NUMBER mailserveroptlist {
                        mailserverset.host = $1;
                        mailserverset.port = $<number>3;
                        addmailserver(&mailserverset);
                  }
                ;

mailserveroptlist : /* EMPTY */
                  | mailserveroptlist mailserveropt
                  ;

mailserveropt   : username {
                        FREE(mailserverset.username);
                        mailserverset.username = $<string>1;
                  }
                | password {
                        FREE(mailserverset.password);
                        mailserverset.password = $<string>1;
                  }
                | ssl
                | sslchecksum
                | sslversion
                | certmd5
                ;

sethttpd        : SET HTTPD httpdlist {
                        if (sslset.flags & SSL_Enabled) {
#ifdef HAVE_OPENSSL
                                if (sslset.pemfile) {
                                        if (sslset.pemchain || sslset.pemkey) {
                                                yyerror2("SSL server option pemfile and pemchain|pemkey are mutually exclusive");
                                        } else if (! file_checkStat(sslset.pemfile, "SSL server PEM file", S_IRWXU | S_IRGRP | S_IXGRP)) {
                                                yyerror2("SSL server PEM file permissions check failed");
                                        } else {
                                                _setSSLOptions(&(Run.httpd.socket.net.ssl));
                                        }
                                } else if (sslset.pemchain && sslset.pemkey) {
                                        if (! file_checkStat(sslset.pemkey, "SSL server private key PEM file", S_IRWXU | S_IRGRP | S_IXGRP)) {
                                                yyerror2("SSL server private key PEM file permissions check failed");
                                        } else {
                                                _setSSLOptions(&(Run.httpd.socket.net.ssl));
                                        }
                                } else {
                                        yyerror2("SSL server PEM file is required (please use ssl pemfile option)");
                                }
#else
                                yyerror2("SSL is not supported");
#endif
                        }
                  }
                ;

httpdlist       : /* EMPTY */
                | httpdlist httpdoption
                ;

httpdoption     : ssl
                | pemfile
                | clientpemfile
                | allowselfcert
                | signature
                | bindaddress
                | allow
                | httpdport
                | httpdsocket
                ;

/* deprecated by "ssl" options since monit 5.21 (kept for backward compatibility) */
pemfile         : PEMFILE PATH {
                        yydeprecated("'pemfile' is deprecated, use 'ssl { pemfile: ... }' instead");
                        _setPEM(&(sslset.pemfile), $2, "SSL server PEM file", true);
                  }
                ;

/* deprecated by "ssl" options since monit 5.21 (kept for backward compatibility) */
clientpemfile   : CLIENTPEMFILE PATH {
                        yydeprecated("'clientpemfile' is deprecated, use 'ssl { pemfile: ... }' instead");
                        _setPEM(&(sslset.clientpemfile), $2, "SSL client PEM file", true);
                  }
                ;

/* deprecated by "ssl" options since monit 5.21 (kept for backward compatibility) */
allowselfcert   : ALLOWSELFCERTIFICATION {
                        yydeprecated("'allowselfcertification' is deprecated, use 'ssl { selfsigned: allow }' instead");
                        sslset.flags = SSL_Enabled;
                        sslset.allowSelfSigned = true;
                  }
                ;

httpdport       : PORT NUMBER readonly {
                        Run.httpd.flags |= Httpd_Net;
                        Run.httpd.socket.net.port = $2;
                        Run.httpd.socket.net.readonly = $<number>3;
                  }
                ;

httpdsocket     : UNIXSOCKET PATH httpdsocketoptionlist {
                        Run.httpd.flags |= Httpd_Unix;
                        FREE(Run.httpd.socket.unix.path);
                        Run.httpd.socket.unix.path = $2;
                  }
                ;

httpdsocketoptionlist : /* EMPTY */
                      | httpdsocketoptionlist httpdsocketoption
                      ;

httpdsocketoption : UID STRING {
                        Run.httpd.flags |= Httpd_UnixUid;
                        Run.httpd.socket.unix.uid = get_uid($2, 0);
                        FREE($2);
                    }
                  | GID STRING {
                        Run.httpd.flags |= Httpd_UnixGid;
                        Run.httpd.socket.unix.gid = get_gid($2, 0);
                        FREE($2);
                    }
                  | UID NUMBER {
                        Run.httpd.flags |= Httpd_UnixUid;
                        Run.httpd.socket.unix.uid = get_uid(NULL, $2);
                    }
                  | GID NUMBER {
                        Run.httpd.flags |= Httpd_UnixGid;
                        Run.httpd.socket.unix.gid = get_gid(NULL, $2);
                    }
                  | PERMISSION NUMBER {
                        Run.httpd.flags |= Httpd_UnixPermission;
                        Run.httpd.socket.unix.permission = check_perm($2);
                    }
                  | READONLY {
                        Run.httpd.socket.unix.readonly = true;
                    }
                  ;

sigenable       : SIGNATURE ENABLE
                | ENABLE SIGNATURE
                ;

sigdisable      : SIGNATURE DISABLE
                | DISABLE SIGNATURE
                ;

signature       : sigenable  {
                        Run.httpd.flags |= Httpd_Signature;
                  }
                | sigdisable {
                        Run.httpd.flags &= ~Httpd_Signature;
                  }
                ;

bindaddress     : ADDRESS STRING {
                        if (Run.httpd.socket.net.address) {
                                yyerror2("The statement has more than one 'address'");
                                FREE($2);
                        } else {
                                Run.httpd.socket.net.address = $2;
                        }
                  }
                ;

allow           : ALLOW STRING':'secretvalue readonly {
                        addcredentials($2, $<string>4, Digest_Cleartext, $<number>5);
                  }
                | ALLOW '@'STRING readonly {
#ifdef HAVE_LIBPAM
                        addpamauth($3, $<number>4);
#else
                        yyerror2("PAM is not supported");
                        FREE($3);
#endif
                  }
                | ALLOW PATH {
                        addhtpasswdentry($2, NULL, Digest_Cleartext);
                        FREE($2);
                  }
                | ALLOW CLEARTEXT PATH {
                        addhtpasswdentry($3, NULL, Digest_Cleartext);
                        FREE($3);
                  }
                | ALLOW MD5HASH PATH {
                        addhtpasswdentry($3, NULL, Digest_Md5);
                        FREE($3);
                  }
                | ALLOW CRYPT PATH {
                        addhtpasswdentry($3, NULL, Digest_Crypt);
                        FREE($3);
                  }
                | ALLOW PATH {
                        htpasswd_file = $2;
                        digesttype = Digest_Cleartext;
                  }
                  allowuserlist {
                        FREE(htpasswd_file);
                  }
                | ALLOW CLEARTEXT PATH {
                        htpasswd_file = $3;
                        digesttype = Digest_Cleartext;
                  }
                  allowuserlist {
                        FREE(htpasswd_file);
                  }
                | ALLOW MD5HASH PATH {
                        htpasswd_file = $3;
                        digesttype = Digest_Md5;
                  }
                  allowuserlist {
                        FREE(htpasswd_file);
                  }
                | ALLOW CRYPT PATH {
                        htpasswd_file = $3;
                        digesttype = Digest_Crypt;
                  }
                  allowuserlist {
                        FREE(htpasswd_file);
                  }
                | ALLOW STRING {
                        if (! Engine_addAllow($2))
                                yywarning2("invalid allow option: %s", $2);
                        FREE($2);
                  }
                ;

allowuserlist   : allowuser
                | allowuserlist allowuser
                ;

allowuser       : STRING {
                        addhtpasswdentry(htpasswd_file, $1, digesttype);
                        FREE($1);
                  }
                ;

readonly        : /* EMPTY */ {
                        $<number>$ = false;
                  }
                | READONLY {
                        $<number>$ = true;
                  }
                ;

checkproc       : CHECKPROC SERVICENAME PIDFILE PATH {
                        createservice(Service_Process, $<string>2, $4, check_process);
                  }
                | CHECKPROC SERVICENAME PATHTOK PATH {
                        createservice(Service_Process, $<string>2, $4, check_process);
                  }
                | CHECKPROC SERVICENAME REGEXMATCH STRING {
                        createservice(Service_Process, $<string>2, $4, check_process);
                        matchset.not = false;
                        matchset.ignore = false;
                        matchset.match_path = NULL;
                        matchset.match_string = Str_dup($4);
                        addmatch(&matchset, Action_Ignored, 0);
                  }
                | CHECKPROC SERVICENAME REGEXMATCH PATH {
                        createservice(Service_Process, $<string>2, $4, check_process);
                        matchset.not = false;
                        matchset.ignore = false;
                        matchset.match_path = NULL;
                        matchset.match_string = Str_dup($4);
                        addmatch(&matchset, Action_Ignored, 0);
                  }
                ;

checkfile       : CHECKFILE SERVICENAME PATHTOK PATH {
                        createservice(Service_File, $<string>2, $4, check_file);
                  }
                ;

checkfilesys    : CHECKFILESYS SERVICENAME PATHTOK PATH {
                        createservice(Service_Filesystem, $<string>2, $4, check_filesystem);
                  }
                | CHECKFILESYS SERVICENAME PATHTOK STRING {
                        createservice(Service_Filesystem, $<string>2, $4, check_filesystem);
                  }
                ;

checkdir        : CHECKDIR SERVICENAME PATHTOK PATH {
                        createservice(Service_Directory, $<string>2, $4, check_directory);
                  }
                ;

checkhost       : CHECKHOST SERVICENAME ADDRESS STRING {
                        createservice(Service_Host, $<string>2, $4, check_remote_host);
                  }
                ;

checknet        : CHECKNET SERVICENAME ADDRESS STRING {
                        createservice(Service_Net, $<string>2, $4, check_net);
                        if (Link_isGetByAddressSupported())
                                current->inf.net->stats = Link_createForAddress($4);
                        else
                                yyerror2("Network monitoring by IP address is not supported on this platform, please use 'check network <foo> with interface <bar>' instead");
                  }
                | CHECKNET SERVICENAME INTERFACE STRING {
                        createservice(Service_Net, $<string>2, $4, check_net);
                        current->inf.net->stats = Link_createForInterface($4);
                  }
                ;

checksystem     : CHECKSYSTEM SERVICENAME {
                        char *servicename = $<string>2;
                        if (Str_sub(servicename, "$HOST")) {
                                char hostname[STRLEN];
                                if (gethostname(hostname, sizeof(hostname))) {
                                        yyerror2("System hostname error -- %s", STRERROR);
                                } else {
                                        Str_replace(&servicename, "$HOST", hostname);
                                }
                        }
                        Run.system = createservice(Service_System, servicename, NULL, check_system); // The name given in the 'check system' statement overrides system hostname
                  }
                ;

checkfifo       : CHECKFIFO SERVICENAME PATHTOK PATH {
                        createservice(Service_Fifo, $<string>2, $4, check_fifo);
                  }
                ;

checkprogram    : CHECKPROGRAM SERVICENAME PATHTOK argumentlist programtimeout {
                        createservice(Service_Program, $<string>2, NULL, check_program);
                        current->program->timeout = $<number>5;
                        current->program->lastOutput = StringBuffer_create(64);
                        current->program->inprogressOutput = StringBuffer_create(64);
                 }
                | CHECKPROGRAM SERVICENAME PATHTOK argumentlist useroptionlist programtimeout {
                        createservice(Service_Program, $<string>2, NULL, check_program);
                        current->program->timeout = $<number>6;
                        current->program->lastOutput = StringBuffer_create(64);
                        current->program->inprogressOutput = StringBuffer_create(64);
                 }
                ;

start           : START argumentlist starttimeout {
                        addcommand(START, $<number>3);
                  }
                | START argumentlist useroptionlist starttimeout {
                        addcommand(START, $<number>4);
                  }
                ;

stop            : STOP argumentlist stoptimeout {
                        addcommand(STOP, $<number>3);
                  }
                | STOP argumentlist useroptionlist stoptimeout {
                        addcommand(STOP, $<number>4);
                  }
                ;


restart         : RESTART argumentlist restarttimeout {
                        addcommand(RESTART, $<number>3);
                  }
                | RESTART argumentlist useroptionlist restarttimeout {
                        addcommand(RESTART, $<number>4);
                  }
                ;

/*
 * A quoted program statement is terminated by the closing quote (ARGEND), so no
 * text following it can be absorbed as an extra argument. An unquoted program is
 * accepted as well, but then it is limited to the program name alone.
 */
argumentlist    : arguments ARGEND
                | arguments {
                        if ((yychar == START || yychar == STOP || yychar == RESTART) && lineno == argumentlineno && ! strpbrk(yytext, " \t=\"'")) {
                                addargument(Str_dup(yytext));
                                yyclearin;
                        }
                        if (command && command->length > 1)
                                yyerror2("A program with arguments must be quoted -- unexpected argument '%s'", command->arg[1]);
                  }
                ;

arguments       : argument {
                        argumentlineno = lineno;
                  }
                | arguments argument {
                        if (command && command->length == 2)
                                argumentlineno = lineno;
                  }
                ;

useroptionlist  : useroption
                | useroptionlist useroption
                ;

argument        : STRING {
                        addargument($1);
                  }
                | PATH {
                        addargument($1);
                  }
                ;

useroption      : UID STRING {
                        addeuid(get_uid($2, 0));
                        FREE($2);
                  }
                | GID STRING {
                        addegid(get_gid($2, 0));
                        FREE($2);
                  }
                | UID NUMBER {
                        addeuid(get_uid(NULL, $2));
                  }
                | GID NUMBER {
                        addegid(get_gid(NULL, $2));
                  }
                ;

username        : USERNAME MAILADDR {
                        $<string>$ = $2;
                  }
                | USERNAME ATWORD {
                        $<string>$ = $2;
                  }
                | USERNAME STRING {
                        $<string>$ = $2;
                  }
                ;

password        : PASSWORD secretvalue {
                        $<string>$ = $<string>2;
                  }
                ;

// The first action runs before the scanner reads the STRING, and yyerror()
// masks the token while the flag is set
secretvalue     : { readingsecret = true; } STRING {
                        readingsecret = false;
                        $<string>$ = $2;
                  }
                ;

database        : DATABASE STRING {
                        $<string>$ = $2;
                  }
                ;

hostname        : /* EMPTY */     {
                        $<string>$ = NULL;
                  }
                | HOSTNAME STRING {
                        $<string>$ = $2;
                  }
                ;

connection      : IF FAILED host port connectionoptlist rate1 THEN action1 recovery_success {
                        /* This is a workaround to support content match without having to create an URL object. 'urloption' creates the Request_T object we need minus the URL object, but with enough information to perform content test.
                           TODO: Parser is in need of refactoring */
                        portset.url_request = urlrequest;
                        portset.check_invers = false;
                        portset.responsetime.operator = responsetimeset.operator;
                        portset.responsetime.limit = responsetimeset.limit;
                        addeventaction(&(portset).action, $<number>8, $<number>9);
                        addport(&(current->portlist), &portset);
                  }
                | IF SUCCEEDED host port connectionoptlist rate1 THEN action1 recovery_failure {
                        portset.url_request = urlrequest;
                        portset.check_invers = true;
                        portset.responsetime.operator = responsetimeset.operator;
                        portset.responsetime.limit = responsetimeset.limit;
                        addeventaction(&(portset).action, $<number>8, $<number>9);
                        addport(&(current->portlist), &portset);
                  }
                ;

connectionoptlist : /* EMPTY */
                | connectionoptlist connectionopt
                ;

connectionopt   : ip
                | type
                | protocol
                | sendexpect
                | urloption
                | connectiontimeout
                | responsetime
                | outgoing
                | retry
                | ssl
                | sslchecksum
                | sslexpire
                ;

connectionurl   : IF FAILED urltest rate1 THEN action1 recovery_success {
                        yydeprecated("'if failed url' is deprecated, use 'if failed port' with 'protocol http' or 'protocol https' instead");
                        portset.check_invers = false;
                        portset.responsetime.operator = responsetimeset.operator;
                        portset.responsetime.limit = responsetimeset.limit;
                        prepare_urlrequest($<url>3);
                        addeventaction(&(portset).action, $<number>6, $<number>7);
                        addport(&(current->portlist), &portset);
                  }
                | IF SUCCEEDED urltest rate1 THEN action1 recovery_failure {
                        yydeprecated("'if succeeded url' is deprecated, use 'if succeeded port' with 'protocol http' or 'protocol https' instead");
                        portset.check_invers = true;
                        portset.responsetime.operator = responsetimeset.operator;
                        portset.responsetime.limit = responsetimeset.limit;
                        prepare_urlrequest($<url>3);
                        addeventaction(&(portset).action, $<number>6, $<number>7);
                        addport(&(current->portlist), &portset);
                  }
                ;

/* The parentheses are kept for backward compatibility, the manual had them until 2014 */
urltest         : URL URLOBJECT connectionurloptlist {
                        $<url>$ = $2;
                  }
                | '(' URL URLOBJECT connectionurloptlist ')' connectionurloptlist {
                        $<url>$ = $3;
                  }
                ;

connectionurloptlist : /* EMPTY */
                | connectionurloptlist connectionurlopt
                ;

connectionurlopt : urloption
                 | connectiontimeout
                 | retry
                 | ssl
                 | sslchecksum
                 | sslexpire
                 ;

connectionunix  : IF FAILED unixsocket connectionuxoptlist rate1 THEN action1 recovery_success {
                        portset.check_invers = false;
                        portset.responsetime.operator = responsetimeset.operator;
                        portset.responsetime.limit = responsetimeset.limit;
                        addeventaction(&(portset).action, $<number>7, $<number>8);
                        addport(&(current->socketlist), &portset);
                  }
                | IF SUCCEEDED unixsocket connectionuxoptlist rate1 THEN action1 recovery_failure {
                        portset.check_invers = true;
                        portset.responsetime.operator = responsetimeset.operator;
                        portset.responsetime.limit = responsetimeset.limit;
                        addeventaction(&(portset).action, $<number>7, $<number>8);
                        addport(&(current->socketlist), &portset);
                  }
                ;

connectionuxoptlist : /* EMPTY */
                | connectionuxoptlist connectionuxopt
                ;

connectionuxopt : type
                | protocol
                | sendexpect
                | connectiontimeout
                | responsetime
                | retry
                ;

icmp            : IF FAILED ICMP icmptype icmpoptlist rate1 THEN action1 recovery_success {
                        icmpset.family = Socket_Ip;
                        icmpset.check_invers = false;
                        icmpset.type = $<number>4;
                        icmpset.responsetime.operator = responsetimeset.operator;
                        icmpset.responsetime.limit = responsetimeset.limit;
                        addeventaction(&(icmpset).action, $<number>8, $<number>9);
                        addicmp(&icmpset);
                  }
                | IF FAILED PING icmpoptlist rate1 THEN action1 recovery_success {
                        icmpset.family = Socket_Ip;
                        icmpset.check_invers = false;
                        icmpset.responsetime.operator = responsetimeset.operator;
                        icmpset.responsetime.limit = responsetimeset.limit;
                        addeventaction(&(icmpset).action, $<number>7, $<number>8);
                        addicmp(&icmpset);
                 }
                | IF FAILED PING4 icmpoptlist rate1 THEN action1 recovery_success {
                        icmpset.family = Socket_Ip4;
                        icmpset.check_invers = false;
                        icmpset.responsetime.operator = responsetimeset.operator;
                        icmpset.responsetime.limit = responsetimeset.limit;
                        addeventaction(&(icmpset).action, $<number>7, $<number>8);
                        addicmp(&icmpset);
                 }
                | IF FAILED PING6 icmpoptlist rate1 THEN action1 recovery_success {
                        icmpset.family = Socket_Ip6;
                        icmpset.check_invers = false;
                        icmpset.responsetime.operator = responsetimeset.operator;
                        icmpset.responsetime.limit = responsetimeset.limit;
                        addeventaction(&(icmpset).action, $<number>7, $<number>8);
                        addicmp(&icmpset);
                 }
                | IF SUCCEEDED ICMP icmptype icmpoptlist rate1 THEN action1 recovery_failure {
                        icmpset.family = Socket_Ip;
                        icmpset.check_invers = true;
                        icmpset.type = $<number>4;
                        icmpset.responsetime.operator = responsetimeset.operator;
                        icmpset.responsetime.limit = responsetimeset.limit;
                        addeventaction(&(icmpset).action, $<number>8, $<number>9);
                        addicmp(&icmpset);
                  }
                | IF SUCCEEDED PING icmpoptlist rate1 THEN action1 recovery_failure {
                        icmpset.family = Socket_Ip;
                        icmpset.check_invers = true;
                        icmpset.responsetime.operator = responsetimeset.operator;
                        icmpset.responsetime.limit = responsetimeset.limit;
                        addeventaction(&(icmpset).action, $<number>7, $<number>8);
                        addicmp(&icmpset);
                 }
                | IF SUCCEEDED PING4 icmpoptlist rate1 THEN action1 recovery_failure {
                        icmpset.family = Socket_Ip4;
                        icmpset.check_invers = true;
                        icmpset.responsetime.operator = responsetimeset.operator;
                        icmpset.responsetime.limit = responsetimeset.limit;
                        addeventaction(&(icmpset).action, $<number>7, $<number>8);
                        addicmp(&icmpset);
                 }
                | IF SUCCEEDED PING6 icmpoptlist rate1 THEN action1 recovery_failure {
                        icmpset.family = Socket_Ip6;
                        icmpset.check_invers = true;
                        icmpset.responsetime.operator = responsetimeset.operator;
                        icmpset.responsetime.limit = responsetimeset.limit;
                        addeventaction(&(icmpset).action, $<number>7, $<number>8);
                        addicmp(&icmpset);
                 }
                ;

icmpoptlist     : /* EMPTY */
                | icmpoptlist icmpopt
                ;

icmpopt         : icmpcount
                | icmpsize
                | icmptimeout
                | icmpoutgoing
                | responsetime
                ;

host            : /* EMPTY */ {
                        portset.hostname = Str_dup(current->type == Service_Host ? current->path : LOCALHOST);
                  }
                | HOST STRING {
                        portset.hostname = $2;
                  }
                ;

port            : PORT NUMBER {
                        portset.target.net.port = $2;
                  }
                ;

unixsocket      : UNIXSOCKET PATH {
                        portset.family = Socket_Unix;
                        portset.target.unix.pathname = $2;
                  }
                ;

ip              : IPV4 {
                        portset.family = Socket_Ip4;
                  }
                | IPV6 {
                        portset.family = Socket_Ip6;
                  }
                ;

type            : TYPE TCP {
                        portset.type = Socket_Tcp;
                  }
                | TYPE TCPSSL typeoptlist { // The typelist is kept for backward compatibility (replaced by ssloptionlist)
                        yydeprecated("'type tcpssl' is deprecated, use 'type tcp' and 'with ssl { ... }' or the secure protocol version like 'protocol https' instead");
                        portset.type = Socket_Tcp;
                        sslset.flags = SSL_Enabled;
                  }
                | TYPE UDP {
                        portset.type = Socket_Udp;
                  }
                ;

typeoptlist     : /* EMPTY */
                | typeoptlist typeopt
                ;

typeopt         : sslversion
                | certmd5
                ;

outgoing        : ADDRESS STRING {
                        _parseOutgoingAddress($<string>2, &(portset.outgoing));
                  }
                ;

protocol        : PROTOCOL {
                        _sanityCheckProtocol();
                  } protocolname
                ;

protocolname    : APACHESTATUS apache_stat_list {
                        portset.protocol = Protocol_get(Protocol_APACHESTATUS);
                  }
                | CLAMAV {
                        portset.protocol = Protocol_get(Protocol_CLAMAV);
                  }
                | DEFAULT {
                        portset.protocol = Protocol_get(Protocol_DEFAULT);
                  }
                | DNS {
                        portset.protocol = Protocol_get(Protocol_DNS);
                  }
                | DWP  {
                        portset.protocol = Protocol_get(Protocol_DWP);
                  }
                | FAIL2BAN {
                        portset.protocol = Protocol_get(Protocol_FAIL2BAN);
                }
                | FTP {
                        portset.protocol = Protocol_get(Protocol_FTP);
                  }
                | GPS {
                        portset.protocol = Protocol_get(Protocol_GPS);
                  }
                | HTTP httplist {
                        portset.protocol = Protocol_get(Protocol_HTTP);
                  }
                | HTTPS httplist {
                        sslset.flags = SSL_Enabled;
                        portset.type = Socket_Tcp;
                        portset.protocol = Protocol_get(Protocol_HTTP);
                 }
                | IMAP {
                        portset.protocol = Protocol_get(Protocol_IMAP);
                  }
                | IMAPS {
                        sslset.flags = SSL_Enabled;
                        portset.type = Socket_Tcp;
                        portset.protocol = Protocol_get(Protocol_IMAP);
                  }
                | LDAP2 {
                        portset.protocol = Protocol_get(Protocol_LDAP2);
                  }
                | LDAP3 {
                        portset.protocol = Protocol_get(Protocol_LDAP3);
                  }
                | LMTP {
                        portset.protocol = Protocol_get(Protocol_LMTP);
                  }
                | MEMCACHE {
                        portset.protocol = Protocol_get(Protocol_MEMCACHE);
                  }
                | MONGODB  {
                        portset.protocol = Protocol_get(Protocol_MONGODB);
                  }
                | MQTT mqttlist {
                        portset.protocol = Protocol_get(Protocol_MQTT);
                  }
                | MYSQL mysqllist {
                        portset.protocol = Protocol_get(Protocol_MYSQL);
                  }
                | MYSQLS mysqllist {
                        sslset.flags = SSL_StartTLS;
                        starttls = true;
                        portset.protocol = Protocol_get(Protocol_MYSQL);
                  }
                | NNTP {
                        portset.protocol = Protocol_get(Protocol_NNTP);
                  }
                | NTP3  {
                        portset.protocol = Protocol_get(Protocol_NTP3);
                        portset.type = Socket_Udp;
                  }
                | PGSQL postgresqllist {
                        portset.protocol = Protocol_get(Protocol_PGSQL);
                  }
                | POP {
                        portset.protocol = Protocol_get(Protocol_POP);
                  }
                | POPS {
                        sslset.flags = SSL_Enabled;
                        portset.type = Socket_Tcp;
                        portset.protocol = Protocol_get(Protocol_POP);
                  }
                | POSTFIXPOLICY {
                        portset.protocol = Protocol_get(Protocol_POSTFIXPOLICY);
                  }
                | RADIUS radiuslist {
                        portset.protocol = Protocol_get(Protocol_RADIUS);
                  }
                | RDATE {
                        portset.protocol = Protocol_get(Protocol_RDATE);
                  }
                | REDIS  {
                        portset.protocol = Protocol_get(Protocol_REDIS);
                  }
                | RSYNC {
                        portset.protocol = Protocol_get(Protocol_RSYNC);
                  }
                | SIEVE {
                        portset.protocol = Protocol_get(Protocol_SIEVE);
                  }
                | SIP siplist {
                        portset.protocol = Protocol_get(Protocol_SIP);
                  }
                | SMTP smtplist {
                        portset.protocol = Protocol_get(Protocol_SMTP);
                  }
                | SMTPS smtplist {
                        sslset.flags = SSL_Enabled;
                        portset.type = Socket_Tcp;
                        portset.protocol = Protocol_get(Protocol_SMTP);
                 }
                | SPAMASSASSIN {
                        portset.protocol = Protocol_get(Protocol_SPAMASSASSIN);
                  }
                | SSH  {
                        portset.protocol = Protocol_get(Protocol_SSH);
                  }
                | TNS {
                        portset.protocol = Protocol_get(Protocol_TNS);
                  }
                | WEBSOCKET websocketlist {
                        portset.protocol = Protocol_get(Protocol_WEBSOCKET);
                  }
                ;

sendexpect      : SEND STRING {
                        if (! protocolset) {
                                portset.protocol = Protocol_get(Protocol_GENERIC);
                                addgeneric(&portset, $2, NULL);
                        } else {
                                yyerror2("The SEND statement is not allowed in the %s protocol context", portset.protocol->name);
                                FREE($2);
                        }
                  }
                | EXPECT STRING {
                        if (! protocolset) {
                                portset.protocol = Protocol_get(Protocol_GENERIC);
                                addgeneric(&portset, NULL, $2);
                        } else {
                                yyerror2("The EXPECT statement is not allowed in the %s protocol context", portset.protocol->name);
                                FREE($2);
                        }
                  }
                ;

websocketlist   : websocket
                | websocketlist websocket
                ;

websocket       : ORIGIN STRING {
                        FREE(portset.parameters.websocket.origin);
                        portset.parameters.websocket.origin = $<string>2;
                  }
                | REQUEST PATH {
                        FREE(portset.parameters.websocket.request);
                        portset.parameters.websocket.request = URL_ensureEscaped($2);
                        FREE($2);
                  }
                | HOST STRING {
                        FREE(portset.parameters.websocket.host);
                        portset.parameters.websocket.host = $<string>2;
                  }
                | VERSIONOPT NUMBER {
                        portset.parameters.websocket.version = $<number>2;
                  }
                ;

smtplist        : /* EMPTY */
                | smtplist smtp
                ;

smtp            : username {
                        FREE(portset.parameters.smtp.username);
                        portset.parameters.smtp.username = $<string>1;
                  }
                | password {
                        FREE(portset.parameters.smtp.password);
                        portset.parameters.smtp.password = $<string>1;
                  }
                ;

mqttlist        : /* EMPTY */
                | mqttlist mqtt
                ;

mqtt            : username {
                        FREE(portset.parameters.mqtt.username);
                        portset.parameters.mqtt.username = $<string>1;
                  }
                | password {
                        FREE(portset.parameters.mqtt.password);
                        portset.parameters.mqtt.password = $<string>1;
                  }
                ;

mysqllist       : /* EMPTY */
                | mysqllist mysql
                ;

mysql           : username {
                        FREE(portset.parameters.mysql.username);
                        portset.parameters.mysql.username = $<string>1;
                  }
                | password {
                        FREE(portset.parameters.mysql.password);
                        portset.parameters.mysql.password = $<string>1;
                  }
                | RSAKEY CHECKSUM checksumoperator STRING {
                        _setRsaKeyChecksum($<string>4, Hash_Unknown);
                  }
                | RSAKEY CHECKSUM MD5HASH checksumoperator STRING {
                        _setRsaKeyChecksum($<string>5, Hash_Md5);
                  }
                | RSAKEY CHECKSUM SHA1HASH checksumoperator STRING {
                        _setRsaKeyChecksum($<string>5, Hash_Sha1);
                  }
                | RSAKEY CHECKSUM SHA256HASH checksumoperator STRING {
                        _setRsaKeyChecksum($<string>5, Hash_Sha256);
                  }
                ;

postgresqllist  : /* EMPTY */
                | postgresqllist postgresql
                ;

postgresql      : username {
                        FREE(portset.parameters.postgresql.username);
                        portset.parameters.postgresql.username = $<string>1;
                  }
                | password {
                        FREE(portset.parameters.postgresql.password);
                        portset.parameters.postgresql.password = $<string>1;
                  }
                | database {
                        FREE(portset.parameters.postgresql.database);
                        portset.parameters.postgresql.database = $<string>1;
                  }
                ;

siplist         : /* EMPTY */
                | siplist sip
                ;

sip             : TARGET MAILADDR {
                        FREE(portset.parameters.sip.target);
                        portset.parameters.sip.target = $2;
                  }
                | TARGET ATWORD {
                        FREE(portset.parameters.sip.target);
                        portset.parameters.sip.target = $2;
                  }
                | TARGET STRING {
                        FREE(portset.parameters.sip.target);
                        portset.parameters.sip.target = $2;
                  }
                | MAXFORWARD NUMBER {
                        portset.parameters.sip.maxforward = verifyMaxForward($2);
                  }
                ;

httplist        : /* EMPTY */
                | httplist http
                ;

http            : username {
                        FREE(portset.parameters.http.username);
                        portset.parameters.http.username = $<string>1;
                  }
                | password {
                        FREE(portset.parameters.http.password);
                        portset.parameters.http.password = $<string>1;
                  }
                | request
                | responsesum
                | status
                | method
                | hostheader
                | httpheaders
                ;

status          : STATUS operator NUMBER {
                        if ($<number>3 < 0) {
                                yyerror2("The status value must be greater or equal to 0");
                        }
                        if (portset.parameters.http.hasStatus) {
                                yyerror2("The test has more than one 'status'");
                        } else {
                                portset.parameters.http.operator = $<number>2;
                                portset.parameters.http.status = $<number>3;
                                portset.parameters.http.hasStatus = true;
                        }
                  }
                ;

method          : METHOD GET {
                        portset.parameters.http.method = Http_Get;
                  }
                | METHOD HEAD {
                        portset.parameters.http.method = Http_Head;
                  }
                ;

request         : REQUEST PATH {
                        if (portset.parameters.http.request)
                                yyerror2("The test has more than one 'request' -- write each 'request' in a test of its own");
                        else
                                portset.parameters.http.request = URL_ensureEscaped($2);
                        FREE($2);
                  }
                | REQUEST STRING {
                        if (portset.parameters.http.request)
                                yyerror2("The test has more than one 'request' -- write each 'request' in a test of its own");
                        else if (STR_DEF($2))
                                portset.parameters.http.request = URL_ensureEscaped($2);
                        FREE($2);
                  }
                ;

responsesum     : CHECKSUM STRING {
                        if (portset.parameters.http.checksum) {
                                yyerror2("The test has more than one 'checksum'");
                                FREE($2);
                        } else {
                                portset.parameters.http.checksum = $2;
                        }
                  }
                ;

hostheader      : HOSTHEADER STRING {
                        addhttpheader(&portset, Str_cat("Host:%s", $2));
                        FREE($2);
                  }
                ;

httpheaders     : HTTPHEADERS '[' httpheaderlist ']'
                ;

httpheaderlist  : /* EMPTY */
                | httpheaderlist HTTPHEADER {
                        addhttpheader(&portset, $2);
                 }
                ;

secret          : SECRET secretvalue {
                        $<string>$ = $<string>2;
                  }
                ;

radiuslist      : /* EMPTY */
                | radiuslist radius
                ;

radius          : secret {
                        FREE(portset.parameters.radius.secret);
                        portset.parameters.radius.secret = $<string>1;
                  }
                ;

apache_stat_list: apache_stat
                | apache_stat_list apache_stat
                ;

apache_stat     : username {
                        FREE(portset.parameters.apachestatus.username);
                        portset.parameters.apachestatus.username = $<string>1;
                  }
                | password {
                        FREE(portset.parameters.apachestatus.password);
                        portset.parameters.apachestatus.password = $<string>1;
                  }
                | PATHTOK PATH {
                        FREE(portset.parameters.apachestatus.path);
                        portset.parameters.apachestatus.path = URL_ensureEscaped($2);
                        FREE($2);
                  }
                | LOGLIMIT operator NUMBER PERCENT {
                        portset.parameters.apachestatus.loglimitOP = $<number>2;
                        portset.parameters.apachestatus.loglimit = $<number>3;
                  }
                | CLOSELIMIT operator NUMBER PERCENT {
                        portset.parameters.apachestatus.closelimitOP = $<number>2;
                        portset.parameters.apachestatus.closelimit = $<number>3;
                  }
                | DNSLIMIT operator NUMBER PERCENT {
                        portset.parameters.apachestatus.dnslimitOP = $<number>2;
                        portset.parameters.apachestatus.dnslimit = $<number>3;
                  }
                | KEEPALIVELIMIT operator NUMBER PERCENT {
                        portset.parameters.apachestatus.keepalivelimitOP = $<number>2;
                        portset.parameters.apachestatus.keepalivelimit = $<number>3;
                  }
                | REPLYLIMIT operator NUMBER PERCENT {
                        portset.parameters.apachestatus.replylimitOP = $<number>2;
                        portset.parameters.apachestatus.replylimit = $<number>3;
                  }
                | REQUESTLIMIT operator NUMBER PERCENT {
                        portset.parameters.apachestatus.requestlimitOP = $<number>2;
                        portset.parameters.apachestatus.requestlimit = $<number>3;
                  }
                | STARTLIMIT operator NUMBER PERCENT {
                        portset.parameters.apachestatus.startlimitOP = $<number>2;
                        portset.parameters.apachestatus.startlimit = $<number>3;
                  }
                | WAITLIMIT operator NUMBER PERCENT {
                        portset.parameters.apachestatus.waitlimitOP = $<number>2;
                        portset.parameters.apachestatus.waitlimit = $<number>3;
                  }
                | GRACEFULLIMIT operator NUMBER PERCENT {
                        portset.parameters.apachestatus.gracefullimitOP = $<number>2;
                        portset.parameters.apachestatus.gracefullimit = $<number>3;
                  }
                | CLEANUPLIMIT operator NUMBER PERCENT {
                        portset.parameters.apachestatus.cleanuplimitOP = $<number>2;
                        portset.parameters.apachestatus.cleanuplimit = $<number>3;
                  }
                ;

exist           : IF NOT EXIST rate1 THEN action1 recovery_success {
                        addeventaction(&(nonexistset).action, $<number>6, $<number>7);
                        addnonexist(&nonexistset);
                  }
                | IF EXIST rate1 THEN action1 recovery_success {
                        addeventaction(&(existset).action, $<number>5, $<number>6);
                        addexist(&existset);
                  }
                ;


pid             : IF CHANGED PID rate1 THEN action1 {
                        addeventaction(&(pidset).action, $<number>6, Action_Ignored);
                        addpid(&pidset);
                  }
                ;

ppid            : IF CHANGED PPID rate1 THEN action1 {
                        addeventaction(&(ppidset).action, $<number>6, Action_Ignored);
                        addppid(&ppidset);
                  }
                ;

uptime          : IF UPTIME operator NUMBER time rate1 THEN action1 recovery_success {
                        uptimeset.operator = $<number>3;
                        uptimeset.uptime = ((unsigned long long)$4 * $<number>5);
                        addeventaction(&(uptimeset).action, $<number>8, $<number>9);
                        adduptime(&uptimeset);
                  }
                ;

responsetime    : RESPONSETIME operator NUMBER MILLISECOND {
                        if (responsetimeset.limit > -1.) {
                                yyerror2("The test has more than one 'responsetime'");
                        } else {
                                responsetimeset.operator = $<number>2;
                                responsetimeset.limit = $3;
                        }
                  }
                | RESPONSETIME operator NUMBER SECOND {
                        if (responsetimeset.limit > -1.) {
                                yyerror2("The test has more than one 'responsetime'");
                        } else {
                                responsetimeset.operator = $<number>2;
                                responsetimeset.limit = $3 * 1000;
                        }
                  }
                ;

icmpcount       : COUNT NUMBER {
                        icmpset.count = $<number>2;
                 }
                ;

icmpsize        : SIZE NUMBER {
                        icmpset.size = $<number>2;
                        if (icmpset.size < 8) {
                                yyerror2("The minimum ping size is 8 bytes");
                        } else if (icmpset.size > 1492) {
                                yyerror2("The maximum ping size is 1492 bytes");
                        }
                 }
                ;

icmptimeout     : TIMEOUT NUMBER SECOND {
                        if ($<number>2 <= 0)
                                yyerror2("The timeout value must be > 0");
                        else
                                icmpset.timeout = $<number>2 * 1000; // timeout is in milliseconds internally
                    }
                  ;

icmpoutgoing    : ADDRESS STRING {
                        _parseOutgoingAddress($<string>2, &(icmpset.outgoing));
                  }
                ;

stoptimeout     : /* EMPTY */ {
                        $<number>$ = Run.limits.stopTimeout;
                  }
                | TIMEOUT NUMBER SECOND {
                        if ($<number>2 <= 0)
                                yyerror2("The timeout value must be > 0");
                        else
                                $<number>$ = $2 * 1000; // milliseconds internally
                  }
                ;

starttimeout    : /* EMPTY */ {
                        $<number>$ = Run.limits.startTimeout;
                  }
                | TIMEOUT NUMBER SECOND {
                        if ($<number>2 <= 0)
                                yyerror2("The timeout value must be > 0");
                        else
                                $<number>$ = $2 * 1000; // milliseconds internally
                  }
                ;

restarttimeout  : /* EMPTY */ {
                        $<number>$ = Run.limits.restartTimeout;
                  }
                | TIMEOUT NUMBER SECOND {
                        if ($<number>2 <= 0)
                                yyerror2("The timeout value must be > 0");
                        else
                                $<number>$ = $2 * 1000; // milliseconds internally
                  }
                ;

programtimeout  : /* EMPTY */ {
                        $<number>$ = Run.limits.programTimeout;
                  }
                | TIMEOUT NUMBER SECOND {
                        if ($<number>2 <= 0)
                                yyerror2("The timeout value must be > 0");
                        else
                                $<number>$ = $2 * 1000; // milliseconds internally
                  }
                ;

nettimeout      : /* EMPTY */ {
                        $<number>$ = Run.limits.networkTimeout;
                  }
                | TIMEOUT NUMBER SECOND {
                        if ($<number>2 <= 0)
                                yyerror2("The timeout value must be > 0");
                        else
                                $<number>$ = $2 * 1000; // net timeout is in milliseconds internally
                  }
                ;

connectiontimeout : TIMEOUT NUMBER SECOND {
                        if ($<number>2 <= 0)
                                yyerror2("The timeout value must be > 0");
                        else
                                portset.timeout = $<number>2 * 1000; // timeout is in milliseconds internally
                    }
                  ;

retry           : RETRY NUMBER {
                        portset.retry = $2;
                  }
                ;

actionrate      : IF NUMBER RESTART NUMBER CYCLE THEN action1 {
                        actionrateset.count = $2;
                        actionrateset.cycle = $4;
                        addeventaction(&(actionrateset).action, $<number>7, Action_Alert);
                        addactionrate(&actionrateset);
                  }
                | IF NUMBER RESTART NUMBER CYCLE THEN TIMEOUT {
                        actionrateset.count = $2;
                        actionrateset.cycle = $4;
                        addeventaction(&(actionrateset).action, Action_Unmonitor, Action_Alert);
                        addactionrate(&actionrateset);
                  }
                ;

urloption       : CONTENT urloperator STRING {
                        seturlrequest($<number>2, $<string>3);
                        FREE($3);
                  }
                ;

urloperator     : EQUAL    { $<number>$ = Operator_Equal; }
                | NOTEQUAL { $<number>$ = Operator_NotEqual; }
                ;

alert           : alertmail formatlist reminder {
                        EventSet_setAll(&mailset.events);
                        addmail($<mail>1, &mailset, &current->maillist);
                  }
                | alertmail '{' eventoptionlist '}' formatlist reminder {
                        addmail($<mail>1, &mailset, &current->maillist);
                  }
                | alertmail NOT '{' eventoptionlist '}' formatlist reminder {
                        EventSet_negate(&mailset.events);
                        addmail($<mail>1, &mailset, &current->maillist);
                  }
                | noalertmail {
                        addmail($<mail>1, &mailset, &current->maillist);
                  }
                ;

alertmail       : ALERT recipients { $<mail>$ = $<mail>2; }
                ;

noalertmail     : NOALERT recipients { $<mail>$ = $<mail>2; }
                ;

recipients      : MAILADDR { $<mail>$ = addrecipient(NULL, $1); }
                | recipients ',' MAILADDR { $<mail>$ = addrecipient($<mail>1, $3); }
                ;

eventoptionlist : eventoption optcomma
                | eventoptionlist eventoption optcomma
                ;

eventoption     : ACTION          { EventSet_setClass(&mailset.events, EventClass_Action); }
                | BYTEIN          { EventSet_setClass(&mailset.events, EventClass_ByteIn); }
                | BYTEOUT         { EventSet_setClass(&mailset.events, EventClass_ByteOut); }
                | CHECKSUM        { EventSet_setClass(&mailset.events, EventClass_Checksum); }
                | CONNECTION      { EventSet_setClass(&mailset.events, EventClass_Connection); }
                | CONTENT         { EventSet_setClass(&mailset.events, EventClass_Content); }
                | DATA            { EventSet_setClass(&mailset.events, EventClass_Data); }
                | EXEC            { EventSet_setClass(&mailset.events, EventClass_Exec); }
                | EXIST           { EventSet_setClass(&mailset.events, EventClass_Exist); }
                | FSFLAG          { EventSet_setClass(&mailset.events, EventClass_FsFlag); }
                | GID             { EventSet_setClass(&mailset.events, EventClass_Gid); }
                | ICMP            { EventSet_setClass(&mailset.events, EventClass_Icmp); }
                | INSTANCE        { EventSet_setClass(&mailset.events, EventClass_Instance); }
                | INVALID         { EventSet_setClass(&mailset.events, EventClass_Invalid); }
                | LINK            { EventSet_setClass(&mailset.events, EventClass_Link); }
                | NONEXIST        { EventSet_setClass(&mailset.events, EventClass_NonExist); }
                | PACKETIN        { EventSet_setClass(&mailset.events, EventClass_PacketIn); }
                | PACKETOUT       { EventSet_setClass(&mailset.events, EventClass_PacketOut); }
                | PERMISSION      { EventSet_setClass(&mailset.events, EventClass_Permission); }
                | PID             { EventSet_setClass(&mailset.events, EventClass_Pid); }
                | PPID            { EventSet_setClass(&mailset.events, EventClass_PPid); }
                | RESOURCE        { EventSet_setClass(&mailset.events, EventClass_Resource); }
                | SATURATION      { EventSet_setClass(&mailset.events, EventClass_Saturation); }
                | SIZE            { EventSet_setClass(&mailset.events, EventClass_Size); }
                | SPEED           { EventSet_setClass(&mailset.events, EventClass_Speed); }
                | STATUS          { EventSet_setClass(&mailset.events, EventClass_Status); }
                | TIMEOUT         { EventSet_setClass(&mailset.events, EventClass_Timeout); }
                | TIME            { EventSet_setClass(&mailset.events, EventClass_Timestamp); }
                | UID             { EventSet_setClass(&mailset.events, EventClass_Uid); }
                | UPTIME          { EventSet_setClass(&mailset.events, EventClass_Uptime); }
                /* Fine-grained event types (keywords which are also lexer tokens). The other event types are matched by name (see the STRING rule) */
                | CPU             { EventSet_set(&mailset.events, Event_Cpu); }
                | TOTALCPU        { EventSet_set(&mailset.events, Event_CpuTotal); }
                | MEMORY          { EventSet_set(&mailset.events, Event_Memory); }
                | TOTALMEMORY     { EventSet_set(&mailset.events, Event_MemoryTotal); }
                | SWAP            { EventSet_set(&mailset.events, Event_Swap); }
                | LOADAVG1        { EventSet_set(&mailset.events, Event_LoadAverage1m); }
                | LOADAVG5        { EventSet_set(&mailset.events, Event_LoadAverage5m); }
                | LOADAVG15       { EventSet_set(&mailset.events, Event_LoadAverage15m); }
                | THREADS         { EventSet_set(&mailset.events, Event_Threads); }
                | CHILDREN        { EventSet_set(&mailset.events, Event_Children); }
                | FILEDESCRIPTORS { EventSet_set(&mailset.events, Event_Filedescriptors); }
                | SERVICETIME     { EventSet_set(&mailset.events, Event_ServiceTime); }
                | SPACE           { EventSet_set(&mailset.events, Event_Space); }
                | INODE           { EventSet_set(&mailset.events, Event_Inode); }
                | HARDLINK        { EventSet_set(&mailset.events, Event_Hardlink); }
                | PAGEIN          { EventSet_set(&mailset.events, Event_Pagein); }
                | PAGEOUT         { EventSet_set(&mailset.events, Event_Pageout); }
                | ATIME           { EventSet_set(&mailset.events, Event_TimestampAccess); }
                | CTIME           { EventSet_set(&mailset.events, Event_TimestampChange); }
                | MTIME           { EventSet_set(&mailset.events, Event_TimestampModify); }
                | CERTIFICATE     { EventSet_set(&mailset.events, Event_Certificate); }
                | RESPONSETIME    { EventSet_set(&mailset.events, Event_ResponseTime); }
                | EUID            { EventSet_set(&mailset.events, Event_Euid); }
                | STRING          {
                        Event_Type id = Event_byName($1);
                        if (id == Event_Null)
                                yyerror2("Unknown event type '%s'", $1);
                        else
                                EventSet_set(&mailset.events, id);
                        FREE($1);
                  }
                ;

formatlist      : /* EMPTY */
                | MAILFORMAT '{' formatoptionlist '}'
                ;

formatoptionlist: formatoption
                | formatoptionlist formatoption
                ;

formatoption    : MAILFROM mailaddress {
                        if (mailset.from) {
                                yyerror2("The mail format has more than one 'from:'");
                                Address_free(&mailset.from);
                        }
                        mailset.from = $<address>2;
                  }
                | MAILREPLYTO mailaddress {
                        if (mailset.replyto) {
                                yyerror2("The mail format has more than one 'reply-to:'");
                                Address_free(&mailset.replyto);
                        }
                        mailset.replyto = $<address>2;
                  }
                | MAILSUBJECT {
                        if (mailset.subject) {
                                yyerror2("The mail format has more than one 'subject:'");
                                FREE(mailset.subject);
                        }
                        mailset.subject = $1;
                  }
                | MAILBODY { mailset.message = $1; }
                ;

mailaddress     : MAILADDR {
                        Address_T a = Address_new();
                        a->address = $1;
                        $<address>$ = a;
                  }
                | STRING MAILADDR {
                        Address_T a = Address_new();
                        if (*$1)
                                a->name = $1;
                        else
                                FREE($1);
                        a->address = $2;
                        $<address>$ = a;
                  }
                ;

every           : EVERY NUMBER CYCLE {
                        _sanityCheckEveryStatement(current);
                        current->every.type = Every_SkipCycles;
                        current->every.spec.cycle.counter = current->every.spec.cycle.number = $2;
                 }
                | EVERY TIMESPEC {
                        _sanityCheckEveryStatement(current);
                        if (Time_incron($2, Time_now()) < 0)
                                yyerror2("Invalid cron specification '%s'", $2);
                        current->every.type = Every_Cron;
                        current->every.spec.cron = $2;
                        // Needs a heartbeat thread
                        Run.needHeartBeat |= true;
                 }
                | NOTEVERY TIMESPEC {
                        _sanityCheckEveryStatement(current);
                        if (Time_incron($2, Time_now()) < 0)
                                yyerror2("Invalid cron specification '%s'", $2);
                        current->every.type = Every_NotInCron;
                        current->every.spec.cron = $2;
                        // Does not need a heartbeat thread
                 }
                ;

mode            : MODE ACTIVE {
                        current->mode = Monitor_Active;
                  }
                | MODE PASSIVE {
                        current->mode = Monitor_Passive;
                  }
                | MODE MANUAL {
                        yydeprecated("'mode manual' is deprecated, use 'onreboot laststate' instead");
                        current->onreboot = Onreboot_Laststate;
                  }
                ;

onreboot        : ONREBOOT START {
                        current->onreboot = Onreboot_Start;
                  }
                | ONREBOOT NOSTART {
                        current->onreboot = Onreboot_Nostart;
                        current->monitor = Monitor_Not;
                  }
                | ONREBOOT LASTSTATE {
                        current->onreboot = Onreboot_Laststate;
                  }
                ;

group           : GROUP STRINGNAME {
                        addservicegroup($2);
                        FREE($2);
                  }
                ;

hostgroups      : HOSTGROUPS '[' hostgrouplist ']'
                ;

hostgrouplist   : /* EMPTY */
                | hostgroupnames
                ;

hostgroupnames  : hostgroupname
                | hostgroupnames ',' hostgroupname
                ;

hostgroupname   : HOSTGROUPNAME {
                        addhostgroup($1);
                  }
                ;


depend          : DEPENDS dependlist
                ;

dependlist      : dependant
                | dependlist ',' dependant
                ;

dependant       : SERVICENAME { adddependant($<string>1); }
                ;

statusvalue     : IF STATUS operator NUMBER rate1 THEN action1 recovery_success {
                        statusset.initialized = true;
                        statusset.operator = $<number>3;
                        statusset.return_value = $<number>4;
                        addeventaction(&(statusset).action, $<number>7, $<number>8);
                        addstatus(&statusset);
                   }
                | IF CHANGED STATUS rate1 THEN action1 {
                        statusset.initialized = false;
                        statusset.operator = Operator_Changed;
                        statusset.return_value = 0;
                        addeventaction(&(statusset).action, $<number>6, Action_Ignored);
                        addstatus(&statusset);
                   }
                ;

resourceprocess : IF resourceprocesslist rate1 THEN action1 recovery_success {
                        addeventaction(&(resourceset).action, $<number>5, $<number>6);
                        addresource(&resourceset);
                   }
                ;

resourceprocesslist : resourceprocessopt
                    | resourceprocesslist resourceprocessopt {
                        yyerror2("A resource test takes one condition -- write each condition in a test of its own");
                      }
                    ;

resourceprocessopt  : resourcecpuproc
                    | resourcememproc
                    | resourcethreads
                    | resourcechild
                    | resourceload
                    | resourceread
                    | resourcewrite
                    ;

resourcesystem  : IF resourcesystemlist rate1 THEN action1 recovery_success {
                        addeventaction(&(resourceset).action, $<number>5, $<number>6);
                        addresource(&resourceset);
                   }
                ;

resourcesystemlist : resourcesystemopt
                   | resourcesystemlist resourcesystemopt {
                        yyerror2("A resource test takes one condition -- write each condition in a test of its own");
                     }
                   ;

resourcesystemopt  : resourceload
                   | resourcemem
                   | resourceswap
                   | resourcepage
                   | resourcecpu
                   ;

resourcecpuproc : CPU operator value PERCENT {
                        resourceset.resource_id = Resource_CpuPercent;
                        resourceset.operator = $<number>2;
                        resourceset.limit = $<real>3;
                  }
                | TOTALCPU operator value PERCENT {
                        resourceset.resource_id = Resource_CpuPercentTotal;
                        resourceset.operator = $<number>2;
                        resourceset.limit = $<real>3;
                  }
                ;

resourcecpu     : resourcecpuid operator value PERCENT {
                        resourceset.resource_id = $<number>1;
                        resourceset.operator = $<number>2;
                        resourceset.limit = $<real>3;
                  }
                ;

resourcecpuid   : CPUUSER {
                        $<number>$ = Resource_CpuUser;
                        if (! (System_Info.statisticsAvailable & Statistics_CpuUser))
                                yywarning2("The CPU user usage statistics is not available on this system");
                  }
                | CPUSYSTEM {
                        $<number>$ = Resource_CpuSystem;
                        if (! (System_Info.statisticsAvailable & Statistics_CpuSystem))
                                yywarning2("The CPU system usage statistics is not available on this system");
                  }
                | CPUWAIT {
                        $<number>$ = Resource_CpuWait;
                        if (! (System_Info.statisticsAvailable & Statistics_CpuIOWait))
                                yywarning2("The CPU I/O wait usage statistics is not available on this system");
                  }
                | CPUNICE {
                        $<number>$ = Resource_CpuNice;
                        if (! (System_Info.statisticsAvailable & Statistics_CpuNice))
                                yywarning2("The CPU nice usage statistics is not available on this system");
                  }
                | CPUHARDIRQ {
                        $<number>$ = Resource_CpuHardIRQ;
                        if (! (System_Info.statisticsAvailable & Statistics_CpuHardIRQ))
                                yywarning2("The CPU hardware IRQ usage statistics is not available on this system");
                  }
                | CPUSOFTIRQ {
                        $<number>$ = Resource_CpuSoftIRQ;
                        if (! (System_Info.statisticsAvailable & Statistics_CpuSoftIRQ))
                                yywarning2("The CPU software IRQ usage statistics is not available on this system");
                  }
                | CPUSTEAL {
                        $<number>$ = Resource_CpuSteal;
                        if (! (System_Info.statisticsAvailable & Statistics_CpuSteal))
                                yywarning2("The CPU steal usage statistics is not available on this system");
                  }
                | CPUGUEST {
                        $<number>$ = Resource_CpuGuest;
                        if (! (System_Info.statisticsAvailable & Statistics_CpuGuest))
                                yywarning2("The CPU guest usage statistics is not available on this system");
                  }
                | CPUGUESTNICE {
                        $<number>$ = Resource_CpuGuestNice;
                        if (! (System_Info.statisticsAvailable & Statistics_CpuGuestNice))
                                yywarning2("The CPU guest nice usage statistics is not available on this system");
                  }
                | CPU {
                        $<number>$ = Resource_CpuPercent;
                  }
                ;

resourcemem     : MEMORY operator value unit {
                        resourceset.resource_id = Resource_MemoryKbyte;
                        resourceset.operator = $<number>2;
                        resourceset.limit = $<real>3 * $<number>4;
                  }
                | MEMORY operator value PERCENT {
                        resourceset.resource_id = Resource_MemoryPercent;
                        resourceset.operator = $<number>2;
                        resourceset.limit = $<real>3;
                  }
                ;

resourcememproc : MEMORY operator value unit {
                        resourceset.resource_id = Resource_MemoryKbyte;
                        resourceset.operator = $<number>2;
                        resourceset.limit = $<real>3 * $<number>4;
                  }
                | MEMORY operator value PERCENT {
                        resourceset.resource_id = Resource_MemoryPercent;
                        resourceset.operator = $<number>2;
                        resourceset.limit = $<real>3;
                  }
                | TOTALMEMORY operator value unit {
                        resourceset.resource_id = Resource_MemoryKbyteTotal;
                        resourceset.operator = $<number>2;
                        resourceset.limit = $<real>3 * $<number>4;
                  }
                | TOTALMEMORY operator value PERCENT  {
                        resourceset.resource_id = Resource_MemoryPercentTotal;
                        resourceset.operator = $<number>2;
                        resourceset.limit = $<real>3;
                  }
                ;

resourceswap    : SWAP operator value unit {
                        resourceset.resource_id = Resource_SwapKbyte;
                        resourceset.operator = $<number>2;
                        resourceset.limit = $<real>3 * $<number>4;
                  }
                | SWAP operator value PERCENT {
                        resourceset.resource_id = Resource_SwapPercent;
                        resourceset.operator = $<number>2;
                        resourceset.limit = $<real>3;
                  }
                ;

resourcepage    : PAGEIN operator NUMBER SECOND {
                        resourceset.resource_id = Resource_Pagein;
                        resourceset.operator = $<number>2;
                        resourceset.limit = $<number>3;
                  }
                | PAGEOUT operator NUMBER SECOND {
                        resourceset.resource_id = Resource_Pageout;
                        resourceset.operator = $<number>2;
                        resourceset.limit = $<number>3;
                  }
                ;

resourcethreads : THREADS operator NUMBER {
                        resourceset.resource_id = Resource_Threads;
                        resourceset.operator = $<number>2;
                        resourceset.limit = $<number>3;
                  }
                ;

resourcechild   : CHILDREN operator NUMBER {
                        resourceset.resource_id = Resource_Children;
                        resourceset.operator = $<number>2;
                        resourceset.limit = $<number>3;
                  }
                ;

resourceload    : resourceloadavg coremultiplier operator value {
                        switch ($<number>1) {
                                case Resource_LoadAverage1m:
                                        resourceset.resource_id = $<number>2 > 1 ? Resource_LoadAveragePerCore1m : $<number>1;
                                        break;
                                case Resource_LoadAverage5m:
                                        resourceset.resource_id = $<number>2 > 1 ? Resource_LoadAveragePerCore5m : $<number>1;
                                        break;
                                case Resource_LoadAverage15m:
                                        resourceset.resource_id = $<number>2 > 1 ? Resource_LoadAveragePerCore15m : $<number>1;
                                        break;
                                default:
                                        resourceset.resource_id = $<number>1;
                                        break;
                        }
                        resourceset.operator = $<number>3;
                        resourceset.limit = $<real>4;
                  }
                ;

resourceloadavg : LOADAVG1  { $<number>$ = Resource_LoadAverage1m; }
                | LOADAVG5  { $<number>$ = Resource_LoadAverage5m; }
                | LOADAVG15 { $<number>$ = Resource_LoadAverage15m; }
                ;

coremultiplier  : /* EMPTY */ { $<number>$ = 1; }
                | CORE        { $<number>$ = System_Info.cpu.count; }
                ;


resourceread    : READ operator value unit currenttime {
                        resourceset.resource_id = Resource_ReadBytes;
                        resourceset.operator = $<number>2;
                        resourceset.limit = $<real>3 * $<number>4;
                  }
                | DISK READ operator value unit currenttime {
                        resourceset.resource_id = Resource_ReadBytesPhysical;
                        resourceset.operator = $<number>3;
                        resourceset.limit = $<real>4 * $<number>5;
                  }
                | DISK READ operator NUMBER OPERATION {
                        resourceset.resource_id = Resource_ReadOperations;
                        resourceset.operator = $<number>3;
                        resourceset.limit = $<number>4;
                  }
                ;

resourcewrite   : WRITE operator value unit currenttime {
                        resourceset.resource_id = Resource_WriteBytes;
                        resourceset.operator = $<number>2;
                        resourceset.limit = $<real>3 * $<number>4;
                  }
                | DISK WRITE operator value unit currenttime {
                        resourceset.resource_id = Resource_WriteBytesPhysical;
                        resourceset.operator = $<number>3;
                        resourceset.limit = $<real>4 * $<number>5;
                  }
                | DISK WRITE operator NUMBER OPERATION {
                        resourceset.resource_id = Resource_WriteOperations;
                        resourceset.operator = $<number>3;
                        resourceset.limit = $<number>4;
                  }
                ;

value           : REAL { $<real>$ = $1; }
                | NUMBER { $<real>$ = (float) $1; }
                ;

timestamptype   : TIME  { $<number>$ = Timestamp_Default; }
                | ATIME { $<number>$ = Timestamp_Access; }
                | CTIME { $<number>$ = Timestamp_Change; }
                | MTIME { $<number>$ = Timestamp_Modification; }
                ;

timestamp       : IF timestamptype operator NUMBER time rate1 THEN action1 recovery_success {
                        timestampset.type = $<number>2;
                        timestampset.operator = $<number>3;
                        timestampset.time = ($4 * $<number>5);
                        addeventaction(&(timestampset).action, $<number>8, $<number>9);
                        addtimestamp(&timestampset);
                  }
                | IF CHANGED timestamptype rate1 THEN action1 {
                        timestampset.type = $<number>3;
                        timestampset.test_changes = true;
                        addeventaction(&(timestampset).action, $<number>6, Action_Ignored);
                        addtimestamp(&timestampset);
                  }
                ;

operator        : /* EMPTY */    { $<number>$ = Operator_Equal; }
                | GREATER        { $<number>$ = Operator_Greater; }
                | GREATEROREQUAL { $<number>$ = Operator_GreaterOrEqual; }
                | LESS           { $<number>$ = Operator_Less; }
                | LESSOREQUAL    { $<number>$ = Operator_LessOrEqual; }
                | EQUAL          { $<number>$ = Operator_Equal; }
                | NOTEQUAL       { $<number>$ = Operator_NotEqual; }
                | CHANGED        { $<number>$ = Operator_Changed; }
                ;

time            : /* EMPTY */ { $<number>$ = Time_Second; }
                | SECOND      { $<number>$ = Time_Second; }
                | MINUTE      { $<number>$ = Time_Minute; }
                | HOUR        { $<number>$ = Time_Hour; }
                | DAY         { $<number>$ = Time_Day; }
                | MONTH       { $<number>$ = Time_Month; }
                ;

totaltime       : MINUTE      { $<number>$ = Time_Minute; }
                | HOUR        { $<number>$ = Time_Hour; }
                | DAY         { $<number>$ = Time_Day; }

currenttime     : /* EMPTY */ { $<number>$ = Time_Second; }
                | SECOND      { $<number>$ = Time_Second; }

// Add timeout to the test action exec command
exectimeout     : /* EMPTY */ {
                        timeout = Run.limits.execTimeout;
                  }
                | TIMEOUT NUMBER SECOND {
                        if ($<number>3 < 0) {
                                yyerror2("The timeout must be greater or equal to 0");
                        }
                        timeout = $2 * 1000; // milliseconds internally
                  }
                ;

repeat          : /* EMPTY */ {
                        repeat = 0;
                  }
                | REPEAT EVERY CYCLE {
                        repeat = 1;
                  }
                | REPEAT EVERY NUMBER CYCLE {
                        if ($<number>3 < 0) {
                                yyerror2("The number of repeat cycles must be greater or equal to 0");
                        }
                        repeat = $<number>3;
                  }
                ;

action          : ALERT {
                        $<number>$ = Action_Alert;
                  }
                | EXEC argumentlist exectimeout repeat {
                        $<number>$ = Action_Exec;
                  }
                | EXEC argumentlist useroptionlist exectimeout repeat
                  {
                        $<number>$ = Action_Exec;
                  }
                | IGNORE {
                        $<number>$ = Action_Ignored;
                  }
                | RESTART {
                        $<number>$ = Action_Restart;
                  }
                | START {
                        $<number>$ = Action_Start;
                  }
                | STOP {
                        $<number>$ = Action_Stop;
                  }
                | UNMONITOR {
                        $<number>$ = Action_Unmonitor;
                  }
                ;

action1         : action {
                        $<number>$ = $<number>1;
                        if ($<number>1 == Action_Exec && command) {
                                repeat1 = repeat;
                                repeat = 0;
                                command->timeout = timeout;
                                timeout = 0;
                                command1 = command;
                                command = NULL;
                        }
                  }
                ;

action2         : action {
                        $<number>$ = $<number>1;
                        if ($<number>1 == Action_Exec && command) {
                                repeat2 = repeat;
                                repeat = 0;
                                command->timeout = timeout;
                                timeout = 0;
                                command2 = command;
                                command = NULL;
                        }
                  }
                ;

rateXcycles     : NUMBER CYCLE {
                        if ($<number>1 < 1 || (unsigned long)$<number>1 > BITMAP_MAX) {
                                yyerror2("The number of cycles must be between 1 and %zu", BITMAP_MAX);
                        } else {
                                rate.count  = $<number>1;
                                rate.cycles = $<number>1;
                        }
                  }
                ;

rateXYcycles    : NUMBER NUMBER CYCLE {
                        if ($<number>2 < 1 || (unsigned long)$<number>2 > BITMAP_MAX) {
                                yyerror2("The number of cycles must be between 1 and %zu", BITMAP_MAX);
                        } else if ($<number>1 < 1 || $<number>1 > $<number>2) {
                                yyerror2("The number of events must be between 1 and less than poll cycles");
                        } else {
                                rate.count  = $<number>1;
                                rate.cycles = $<number>2;
                        }
                  }
                ;

rate1           : /* EMPTY */
                | rateXcycles {
                        rate1.count = rate.count;
                        rate1.cycles = rate.cycles;
                        reset_rateset(&rate);
                  }
                | rateXYcycles {
                        rate1.count = rate.count;
                        rate1.cycles = rate.cycles;
                        reset_rateset(&rate);
                }
                ;

rate2           : /* EMPTY */
                | rateXcycles {
                        rate2.count = rate.count;
                        rate2.cycles = rate.cycles;
                        reset_rateset(&rate);
                  }
                | rateXYcycles {
                        rate2.count = rate.count;
                        rate2.cycles = rate.cycles;
                        reset_rateset(&rate);
                }
                ;

recovery_success : /* EMPTY */ {
                        $<number>$ = Action_Alert;
                  }
                | ELSE action2 {
                        $<number>$ = $<number>2;
                  }
                | ELSE IF RECOVERED rate2 THEN action2 {
                        $<number>$ = $<number>6;
                  }
                | ELSE IF PASSED rate2 THEN action2 {
                        $<number>$ = $<number>6;
                  }
                | ELSE IF SUCCEEDED rate2 THEN action2 {
                        $<number>$ = $<number>6;
                  }
                ;

recovery_failure : /* EMPTY */ {
                        $<number>$ = Action_Alert;
                  }
                | ELSE action2 {
                        $<number>$ = $<number>2;
                  }
                | ELSE IF FAILED rate2 THEN action2 {
                        $<number>$ = $<number>6;
                  }
                ;

checksum        : IF FAILED hashtype CHECKSUM rate1 THEN action1 recovery_success {
                        addeventaction(&(checksumset).action, $<number>7, $<number>8);
                        addchecksum(&checksumset);
                  }
                | IF FAILED hashtype CHECKSUM EXPECT STRING rate1 THEN action1
                  recovery_success {
                        snprintf(checksumset.hash, sizeof(checksumset.hash), "%s", $6);
                        FREE($6);
                        addeventaction(&(checksumset).action, $<number>9, $<number>10);
                        addchecksum(&checksumset);
                  }
                | IF CHANGED hashtype CHECKSUM rate1 THEN action1 {
                        checksumset.test_changes = true;
                        addeventaction(&(checksumset).action, $<number>7, Action_Ignored);
                        addchecksum(&checksumset);
                  }
                ;
hashtype        : /* EMPTY */  { checksumset.type = Hash_Unknown; }
                | MD5HASH      { checksumset.type = Hash_Md5; }
                | SHA1HASH     { checksumset.type = Hash_Sha1; }
                | SHA256HASH   { checksumset.type = Hash_Sha256; }
                ;

inode           : IF INODE operator NUMBER rate1 THEN action1 recovery_success {
                        filesystemset.resource = Resource_Inode;
                        filesystemset.operator = $<number>3;
                        filesystemset.limit_absolute = $4;
                        addeventaction(&(filesystemset).action, $<number>7, $<number>8);
                        addfilesystem(&filesystemset);
                  }
                | IF INODE operator value PERCENT rate1 THEN action1 recovery_success {
                        filesystemset.resource = Resource_Inode;
                        filesystemset.operator = $<number>3;
                        filesystemset.limit_percent = $<real>4;
                        addeventaction(&(filesystemset).action, $<number>8, $<number>9);
                        addfilesystem(&filesystemset);
                  }
                | IF INODE TFREE operator NUMBER rate1 THEN action1 recovery_success {
                        filesystemset.resource = Resource_InodeFree;
                        filesystemset.operator = $<number>4;
                        filesystemset.limit_absolute = $5;
                        addeventaction(&(filesystemset).action, $<number>8, $<number>9);
                        addfilesystem(&filesystemset);
                  }
                | IF INODE TFREE operator value PERCENT rate1 THEN action1 recovery_success {
                        filesystemset.resource = Resource_InodeFree;
                        filesystemset.operator = $<number>4;
                        filesystemset.limit_percent = $<real>5;
                        addeventaction(&(filesystemset).action, $<number>9, $<number>10);
                        addfilesystem(&filesystemset);
                  }
                ;

space           : IF SPACE operator value unit rate1 THEN action1 recovery_success {
                        filesystemset.resource = Resource_Space;
                        filesystemset.operator = $<number>3;
                        filesystemset.limit_absolute = $<real>4 * $<number>5;
                        addeventaction(&(filesystemset).action, $<number>8, $<number>9);
                        addfilesystem(&filesystemset);
                  }
                | IF SPACE operator value PERCENT rate1 THEN action1 recovery_success {
                        filesystemset.resource = Resource_Space;
                        filesystemset.operator = $<number>3;
                        filesystemset.limit_percent = $<real>4;
                        addeventaction(&(filesystemset).action, $<number>8, $<number>9);
                        addfilesystem(&filesystemset);
                  }
                | IF SPACE TFREE operator value unit rate1 THEN action1 recovery_success {
                        filesystemset.resource = Resource_SpaceFree;
                        filesystemset.operator = $<number>4;
                        filesystemset.limit_absolute = $<real>5 * $<number>6;
                        addeventaction(&(filesystemset).action, $<number>9, $<number>10);
                        addfilesystem(&filesystemset);
                  }
                | IF SPACE TFREE operator value PERCENT rate1 THEN action1 recovery_success {
                        filesystemset.resource = Resource_SpaceFree;
                        filesystemset.operator = $<number>4;
                        filesystemset.limit_percent = $<real>5;
                        addeventaction(&(filesystemset).action, $<number>9, $<number>10);
                        addfilesystem(&filesystemset);
                  }
                ;

read            : IF READ operator value unit currenttime rate1 THEN action1 recovery_success {
                        filesystemset.resource = Resource_ReadBytes;
                        filesystemset.operator = $<number>3;
                        filesystemset.limit_absolute = $<real>4 * $<number>5;
                        addeventaction(&(filesystemset).action, $<number>9, $<number>10);
                        addfilesystem(&filesystemset);
                  }
                | IF READ operator NUMBER OPERATION rate1 THEN action1 recovery_success {
                        filesystemset.resource = Resource_ReadOperations;
                        filesystemset.operator = $<number>3;
                        filesystemset.limit_absolute = $<number>4;
                        addeventaction(&(filesystemset).action, $<number>8, $<number>9);
                        addfilesystem(&filesystemset);
                  }
                ;

write           : IF WRITE operator value unit currenttime rate1 THEN action1 recovery_success {
                        filesystemset.resource = Resource_WriteBytes;
                        filesystemset.operator = $<number>3;
                        filesystemset.limit_absolute = $<real>4 * $<number>5;
                        addeventaction(&(filesystemset).action, $<number>9, $<number>10);
                        addfilesystem(&filesystemset);
                  }
                | IF WRITE operator NUMBER OPERATION rate1 THEN action1 recovery_success {
                        filesystemset.resource = Resource_WriteOperations;
                        filesystemset.operator = $<number>3;
                        filesystemset.limit_absolute = $<number>4;
                        addeventaction(&(filesystemset).action, $<number>8, $<number>9);
                        addfilesystem(&filesystemset);
                  }
                ;

servicetime     : IF SERVICETIME operator NUMBER MILLISECOND rate1 THEN action1 recovery_success {
                        filesystemset.resource = Resource_ServiceTime;
                        filesystemset.operator = $<number>3;
                        filesystemset.limit_absolute = $<number>4;
                        addeventaction(&(filesystemset).action, $<number>8, $<number>9);
                        addfilesystem(&filesystemset);
                  }
                | IF SERVICETIME operator value SECOND rate1 THEN action1 recovery_success {
                        filesystemset.resource = Resource_ServiceTime;
                        filesystemset.operator = $<number>3;
                        filesystemset.limit_absolute = $<real>4 * 1000;
                        addeventaction(&(filesystemset).action, $<number>8, $<number>9);
                        addfilesystem(&filesystemset);
                  }
                ;

fsflag          : IF CHANGED FSFLAG rate1 THEN action1 {
                        addeventaction(&(fsflagset).action, $<number>6, Action_Ignored);
                        addfsflag(&fsflagset);
                  }
                ;

unit            : /* empty */  { $<number64>$ = Unit_Byte; }
                | BYTE         { $<number64>$ = Unit_Byte; }
                | KILOBYTE     { $<number64>$ = Unit_Kilobyte; }
                | MEGABYTE     { $<number64>$ = Unit_Megabyte; }
                | GIGABYTE     { $<number64>$ = Unit_Gigabyte; }
                ;

permission      : IF FAILED PERMISSION NUMBER rate1 THEN action1 recovery_success {
                        permset.perm = check_perm($4);
                        addeventaction(&(permset).action, $<number>7, $<number>8);
                        addperm(&permset);
                  }
                | IF CHANGED PERMISSION rate1 THEN action1 recovery_success {
                        permset.test_changes = true;
                        addeventaction(&(permset).action, $<number>6, Action_Ignored);
                        addperm(&permset);
                  }
                ;

programmatch    : IF CONTENT urloperator STRING rate1 THEN action1 {
                        matchset.not = $<number>3 == Operator_Equal ? false : true;
                        matchset.ignore = false;
                        matchset.match_path = NULL;
                        matchset.match_string = $4;
                        addmatch(&matchset, $<number>7, 0);
                  }
                | IF CONTENT CHANGED rate1 THEN action1 recovery_success {
                        addoutputchange(false, $<number>6, $<number>7);
                  }
                | IF CONTENT NOT CHANGED rate1 THEN action1 recovery_success {
                        addoutputchange(true, $<number>7, $<number>8);
                  }
                ;

match           : IF CONTENT urloperator PATH rate1 THEN action1 {
                        matchset.not = $<number>3 == Operator_Equal ? false : true;
                        matchset.ignore = false;
                        matchset.match_path = $4;
                        matchset.match_string = NULL;
                        addmatchpath(&matchset, $<number>7);
                        FREE($4);
                  }
                | IF CONTENT urloperator STRING rate1 THEN action1 {
                        matchset.not = $<number>3 == Operator_Equal ? false : true;
                        matchset.ignore = false;
                        matchset.match_path = NULL;
                        matchset.match_string = $4;
                        addmatch(&matchset, $<number>7, 0);
                  }
                | IGNORE CONTENT urloperator PATH {
                        matchset.not = $<number>3 == Operator_Equal ? false : true;
                        matchset.ignore = true;
                        matchset.match_path = $4;
                        matchset.match_string = NULL;
                        addmatchpath(&matchset, Action_Ignored);
                        FREE($4);
                  }
                | IGNORE CONTENT urloperator STRING {
                        matchset.not = $<number>3 == Operator_Equal ? false : true;
                        matchset.ignore = true;
                        matchset.match_path = NULL;
                        matchset.match_string = $4;
                        addmatch(&matchset, Action_Ignored, 0);
                  }
                /* The below REGEXMATCH statement is deprecated (replaced by CONTENT) */
                | IF matchflagnot REGEXMATCH PATH rate1 THEN action1 {
                        yydeprecated("'if match' with path is deprecated, use 'if content' instead");
                        matchset.ignore = false;
                        matchset.match_path = $4;
                        matchset.match_string = NULL;
                        addmatchpath(&matchset, $<number>7);
                        FREE($4);
                  }
                | IF matchflagnot REGEXMATCH STRING rate1 THEN action1 {
                        yydeprecated("'if match' is deprecated, use 'if content' instead");
                        matchset.ignore = false;
                        matchset.match_path = NULL;
                        matchset.match_string = $4;
                        addmatch(&matchset, $<number>7, 0);
                  }
                | IGNORE matchflagnot REGEXMATCH PATH {
                        yydeprecated("'ignore match' is deprecated, use 'ignore content' instead");
                        matchset.ignore = true;
                        matchset.match_path = $4;
                        matchset.match_string = NULL;
                        addmatchpath(&matchset, Action_Ignored);
                        FREE($4);
                  }
                | IGNORE matchflagnot REGEXMATCH STRING {
                        yydeprecated("'ignore match' is deprecated, use 'ignore content' instead");
                        matchset.ignore = true;
                        matchset.match_path = NULL;
                        matchset.match_string = $4;
                        addmatch(&matchset, Action_Ignored, 0);
                  }
                ;

matchflagnot    : /* EMPTY */ {
                        matchset.not = false;
                  }
                | NOT {
                        matchset.not = true;
                  }
                ;


size            : IF SIZE operator NUMBER unit rate1 THEN action1 recovery_success {
                        sizeset.operator = $<number>3;
                        sizeset.size = ((unsigned long long)$4 * $<number>5);
                        addeventaction(&(sizeset).action, $<number>8, $<number>9);
                        addsize(&sizeset);
                  }
                | IF CHANGED SIZE rate1 THEN action1 {
                        sizeset.test_changes = true;
                        addeventaction(&(sizeset).action, $<number>6, Action_Ignored);
                        addsize(&sizeset);
                  }
                ;

hardlink        : IF HARDLINK operator NUMBER rate1 THEN action1 recovery_success {
                        nlinkset.operator = $<number>3;
                        nlinkset.nlink = ((unsigned long long)$4);
                        addeventaction(&(nlinkset).action, $<number>7, $<number>8);
                        addnlink(&nlinkset);
                  }
                | IF CHANGED HARDLINK rate1 THEN action1 {
                        nlinkset.test_changes = true;
                        addeventaction(&(nlinkset).action, $<number>6, Action_Ignored);
                        addnlink(&nlinkset);
                  }
                ;


uid             : IF FAILED UID STRING rate1 THEN action1 recovery_success {
                        uidset.uid = get_uid($4, 0);
                        addeventaction(&(uidset).action, $<number>7, $<number>8);
                        adduid(&(current->uid), "uid", &uidset);
                        FREE($4);
                  }
                | IF FAILED UID NUMBER rate1 THEN action1 recovery_success {
                    uidset.uid = get_uid(NULL, $4);
                    addeventaction(&(uidset).action, $<number>7, $<number>8);
                    adduid(&(current->uid), "uid", &uidset);
                  }
                ;

euid            : IF FAILED EUID STRING rate1 THEN action1 recovery_success {
                        uidset.uid = get_uid($4, 0);
                        addeventaction(&(uidset).action, $<number>7, $<number>8);
                        adduid(&(current->euid), "euid", &uidset);
                        FREE($4);
                  }
                | IF FAILED EUID NUMBER rate1 THEN action1 recovery_success {
                        uidset.uid = get_uid(NULL, $4);
                        addeventaction(&(uidset).action, $<number>7, $<number>8);
                        adduid(&(current->euid), "euid", &uidset);
                  }
                ;

secattr         : IF FAILED SECURITY ATTRIBUTE secattr_value rate1 THEN action1 recovery_success {
                        addsecurityattribute($<string>5, StringOperator_NotEqual, $<number>8, $<number>9);
                  }
                | IF SECURITY ATTRIBUTE secattr_operator secattr_value rate1 THEN action1 recovery_success {
                        addsecurityattribute($<string>5, $<number>4, $<number>8, $<number>9);
                  }
                ;

secattr_operator : EQUAL {
                        $<number>$ = StringOperator_Equal;
                }
                | NOTEQUAL {
                        $<number>$ = StringOperator_NotEqual;
                }
                | REGEXMATCH {
                        $<number>$ = StringOperator_RegexMatch;
                }
                | REGEXNOMATCH {
                        $<number>$ = StringOperator_RegexNoMatch;
                }
                ;

secattr_value   : STRING {
                        $<string>$ = $1;
                  }
                | PATH {
                        $<string>$ = $1;
                }
                ;

filedescriptorssystem : IF FILEDESCRIPTORS operator NUMBER rate1 THEN action1 recovery_success {
                        if (System_Info.statisticsAvailable & Statistics_FiledescriptorsPerSystem)
                                addfiledescriptors($<number>3, false, (long long)$4, -1., $<number>7, $<number>8);
                        else
                                yywarning2("The per-system filedescriptors statistics is not available on this system");
                  }
                | IF FILEDESCRIPTORS operator value PERCENT rate1 THEN action1 recovery_success {
                        if (System_Info.statisticsAvailable & Statistics_FiledescriptorsPerSystem)
                                addfiledescriptors($<number>3, false, -1LL, $<real>4, $<number>8, $<number>9);
                        else
                                yywarning2("The per-system filedescriptors statistics is not available on this system");
                  }
                ;

filedescriptorsprocess : IF FILEDESCRIPTORS operator NUMBER rate1 THEN action1 recovery_success {
                        if (System_Info.statisticsAvailable & Statistics_FiledescriptorsPerProcess)
                                addfiledescriptors($<number>3, false, (long long)$4, -1., $<number>7, $<number>8);
                        else
                                yywarning2("The per-process filedescriptors statistics is not available on this system");
                  }
                | IF FILEDESCRIPTORS operator value PERCENT rate1 THEN action1 recovery_success {
                        if (System_Info.statisticsAvailable & Statistics_FiledescriptorsPerProcessMax)
                                addfiledescriptors($<number>3, false, -1LL, $<real>4, $<number>8, $<number>9);
                        else
                                yywarning2("The per-process filedescriptors maximum is not exposed on this system, so we cannot compute usage %%, please use the test with absolute value");
                  }
                ;

filedescriptorsprocesstotal : IF TOTAL FILEDESCRIPTORS operator NUMBER rate1 THEN action1 recovery_success {
                        if (System_Info.statisticsAvailable & Statistics_FiledescriptorsPerProcess)
                                addfiledescriptors($<number>4, true, (long long)$5, -1., $<number>8, $<number>9);
                        else
                                yywarning2("The per-process filedescriptors statistics is not available on this system");
                  }
                ;

gid             : IF FAILED GID STRING rate1 THEN action1 recovery_success {
                        gidset.gid = get_gid($4, 0);
                        addeventaction(&(gidset).action, $<number>7, $<number>8);
                        addgid(&gidset);
                        FREE($4);
                  }
                | IF FAILED GID NUMBER rate1 THEN action1 recovery_success {
                        gidset.gid = get_gid(NULL, $4);
                        addeventaction(&(gidset).action, $<number>7, $<number>8);
                        addgid(&gidset);
                  }
                ;

linkstatus   : IF FAILED LINK rate1 THEN action1 recovery_success { /* Deprecated */
                        yydeprecated("'if failed link' is deprecated, use 'if link down' instead");
                        addeventaction(&(linkstatusset).action, $<number>6, $<number>7);
                        addlinkstatus(current, &linkstatusset);
                  }
             | IF LINK DOWN rate1 THEN action1 recovery_success {
                        linkstatusset.check_invers = false;
                        addeventaction(&(linkstatusset).action, $<number>6, $<number>7);
                        addlinkstatus(current, &linkstatusset);
                  }
             | IF LINK UP rate1 THEN action1 recovery_failure {
                        linkstatusset.check_invers = true;
                        addeventaction(&(linkstatusset).action, $<number>6, $<number>7);
                        addlinkstatus(current, &linkstatusset);
                  }
                ;

linkerror    : IF LINK ERRORS rate1 THEN action1 recovery_success {
                        addeventaction(&(linkerrorset).action, $<number>6, $<number>7);
                        addlinkerror(current, &linkerrorset);
                  }
                ;

linkspeed    : IF CHANGED LINK rate1 THEN action1 recovery_success {
                        addeventaction(&(linkspeedset).action, $<number>6, $<number>7);
                        addlinkspeed(current, &linkspeedset);
                  }

linksaturation : IF SATURATION operator NUMBER PERCENT rate1 THEN action1 recovery_success {
                        linksaturationset.operator = $<number>3;
                        linksaturationset.limit = (unsigned long long)$4;
                        addeventaction(&(linksaturationset).action, $<number>8, $<number>9);
                        addlinksaturation(current, &linksaturationset);
                  }
                ;

upload          : IF UPLOAD operator NUMBER unit currenttime rate1 THEN action1 recovery_success {
                        bandwidthset.operator = $<number>3;
                        bandwidthset.limit = ((unsigned long long)$4 * $<number>5);
                        bandwidthset.rangecount = 1;
                        bandwidthset.range = $<number>6;
                        addeventaction(&(bandwidthset).action, $<number>9, $<number>10);
                        addbandwidth(&(current->uploadbyteslist), &bandwidthset);
                  }
                | IF TOTAL UPLOAD operator NUMBER unit totaltime rate1 THEN action1 recovery_success {
                        bandwidthset.operator = $<number>4;
                        bandwidthset.limit = ((unsigned long long)$5 * $<number>6);
                        bandwidthset.rangecount = 1;
                        bandwidthset.range = $<number>7;
                        addeventaction(&(bandwidthset).action, $<number>10, $<number>11);
                        addbandwidth(&(current->uploadbyteslist), &bandwidthset);
                  }
                | IF TOTAL UPLOAD operator NUMBER unit NUMBER totaltime rate1 THEN action1 recovery_success {
                        bandwidthset.operator = $<number>4;
                        bandwidthset.limit = ((unsigned long long)$5 * $<number>6);
                        bandwidthset.rangecount = $7;
                        bandwidthset.range = $<number>8;
                        addeventaction(&(bandwidthset).action, $<number>11, $<number>12);
                        addbandwidth(&(current->uploadbyteslist), &bandwidthset);
                  }
                | IF UPLOAD operator NUMBER PACKET currenttime rate1 THEN action1 recovery_success {
                        bandwidthset.operator = $<number>3;
                        bandwidthset.limit = (unsigned long long)$4;
                        bandwidthset.rangecount = 1;
                        bandwidthset.range = $<number>6;
                        addeventaction(&(bandwidthset).action, $<number>9, $<number>10);
                        addbandwidth(&(current->uploadpacketslist), &bandwidthset);
                  }
                | IF TOTAL UPLOAD operator NUMBER PACKET totaltime rate1 THEN action1 recovery_success {
                        bandwidthset.operator = $<number>4;
                        bandwidthset.limit = (unsigned long long)$5;
                        bandwidthset.rangecount = 1;
                        bandwidthset.range = $<number>7;
                        addeventaction(&(bandwidthset).action, $<number>10, $<number>11);
                        addbandwidth(&(current->uploadpacketslist), &bandwidthset);
                  }
                | IF TOTAL UPLOAD operator NUMBER PACKET NUMBER totaltime rate1 THEN action1 recovery_success {
                        bandwidthset.operator = $<number>4;
                        bandwidthset.limit = (unsigned long long)$5;
                        bandwidthset.rangecount = $7;
                        bandwidthset.range = $<number>8;
                        addeventaction(&(bandwidthset).action, $<number>11, $<number>12);
                        addbandwidth(&(current->uploadpacketslist), &bandwidthset);
                  }
                ;

download        : IF DOWNLOAD operator NUMBER unit currenttime rate1 THEN action1 recovery_success {
                        bandwidthset.operator = $<number>3;
                        bandwidthset.limit = ((unsigned long long)$4 * $<number>5);
                        bandwidthset.rangecount = 1;
                        bandwidthset.range = $<number>6;
                        addeventaction(&(bandwidthset).action, $<number>9, $<number>10);
                        addbandwidth(&(current->downloadbyteslist), &bandwidthset);
                  }
                | IF TOTAL DOWNLOAD operator NUMBER unit totaltime rate1 THEN action1 recovery_success {
                        bandwidthset.operator = $<number>4;
                        bandwidthset.limit = ((unsigned long long)$5 * $<number>6);
                        bandwidthset.rangecount = 1;
                        bandwidthset.range = $<number>7;
                        addeventaction(&(bandwidthset).action, $<number>10, $<number>11);
                        addbandwidth(&(current->downloadbyteslist), &bandwidthset);
                  }
                | IF TOTAL DOWNLOAD operator NUMBER unit NUMBER totaltime rate1 THEN action1 recovery_success {
                        bandwidthset.operator = $<number>4;
                        bandwidthset.limit = ((unsigned long long)$5 * $<number>6);
                        bandwidthset.rangecount = $7;
                        bandwidthset.range = $<number>8;
                        addeventaction(&(bandwidthset).action, $<number>11, $<number>12);
                        addbandwidth(&(current->downloadbyteslist), &bandwidthset);
                  }
                | IF DOWNLOAD operator NUMBER PACKET currenttime rate1 THEN action1 recovery_success {
                        bandwidthset.operator = $<number>3;
                        bandwidthset.limit = (unsigned long long)$4;
                        bandwidthset.rangecount = 1;
                        bandwidthset.range = $<number>6;
                        addeventaction(&(bandwidthset).action, $<number>9, $<number>10);
                        addbandwidth(&(current->downloadpacketslist), &bandwidthset);
                  }
                | IF TOTAL DOWNLOAD operator NUMBER PACKET totaltime rate1 THEN action1 recovery_success {
                        bandwidthset.operator = $<number>4;
                        bandwidthset.limit = (unsigned long long)$5;
                        bandwidthset.rangecount = 1;
                        bandwidthset.range = $<number>7;
                        addeventaction(&(bandwidthset).action, $<number>10, $<number>11);
                        addbandwidth(&(current->downloadpacketslist), &bandwidthset);
                  }
                | IF TOTAL DOWNLOAD operator NUMBER PACKET NUMBER totaltime rate1 THEN action1 recovery_success {
                        bandwidthset.operator = $<number>4;
                        bandwidthset.limit = (unsigned long long)$5;
                        bandwidthset.rangecount = $7;
                        bandwidthset.range = $<number>8;
                        addeventaction(&(bandwidthset).action, $<number>11, $<number>12);
                        addbandwidth(&(current->downloadpacketslist), &bandwidthset);
                  }
                ;

icmptype        : TYPE ICMPECHO { $<number>$ = ICMP_ECHO; }
                ;

reminder        : /* EMPTY */           { mailset.reminder = 0; }
                | REMINDER NUMBER       { mailset.reminder = $<number>2; }
                | REMINDER NUMBER CYCLE { mailset.reminder = $<number>2; }
                ;

%%


/* -------------------------------------------------------- Parser interface */


/*
 * Syntactic error routine. This routine is automatically
 * called by the parser or lexer on a syntax error
 */
void yyerror(const char *s, ...) {
        assert(s);
        char *msg = NULL;
        va_list ap;
        va_start(ap, s);
        msg = Str_vcat(s, ap);
        va_end(ap);
        if (STR_DEF(yytext))
                Log_error("%s:%i: %s '%s'\n", currentfile, lineno, msg, readingsecret ? "****" : yytext);
        else
                Log_error("%s:%i: %s\n", currentfile, lineno, msg);
        cfg_errflag++;
        FREE(msg);
}


/*
 * Syntactical warning routine
 */
void yywarning(const char *s, ...) {
        assert(s);
        char *msg = NULL;
        va_list ap;
        va_start(ap, s);
        msg = Str_vcat(s, ap);
        va_end(ap);
        if (STR_DEF(yytext))
                Log_warning("%s:%i: %s '%s'\n", currentfile, lineno, msg, yytext);
        else
                Log_warning("%s:%i: %s\n", currentfile, lineno, msg);
        FREE(msg);
}


/*
 * Semantic error routine. Reports the error with the location of the
 * statement being read, or the error alone when there is no such
 * statement, after the control file is read
 */
void yyerror2(const char *s, ...) {
        assert(s);
        char *msg = NULL;
        va_list ap;
        va_start(ap, s);
        msg = Str_vcat(s, ap);
        va_end(ap);
        if (yyruleloc.line)
                Log_error("%s:%i: %s\n", yyruleloc.file, yyruleloc.line, msg);
        else
                Log_error("%s\n", msg);
        cfg_errflag++;
        FREE(msg);
}


/*
 * Semantic warning routine
 */
void yywarning2(const char *s, ...) {
        assert(s);
        char *msg = NULL;
        va_list ap;
        va_start(ap, s);
        msg = Str_vcat(s, ap);
        va_end(ap);
        Log_warning("%s:%i: %s\n", yyruleloc.file, yyruleloc.line, msg);
        FREE(msg);
}


/*
 * Report the first line of the file that is not valid UTF-8. A comment, from
 * a '#' that starts a word outside a string quoted on the same line, is not
 * checked
 */
void yyutf8(const char *path) {
        FILE *f = fopen(path, "r");
        if (! f)
                return; // The caller reports it
        char *line = NULL;
        size_t size = 0;
        for (int n = 1; getline(&line, &size, f) != -1; n++) {
                for (char *p = line; *p; p++) {
                        if (*p == '"' || *p == '\'') {
                                char *q = strchr(p + 1, *p);
                                if (q)
                                        p = q;
                        } else if (*p == '#') {
                                // A word starts after a character that {str} in l.l excludes
                                if (p == line || (unsigned char)p[-1] <= '!' || strchr("@:{}\"';(),%", p[-1])) {
                                        *p = 0;
                                        break;
                                }
                        }
                }
                if (! Str_isUTF8(line)) {
                        Log_error("%s:%i: Invalid UTF-8 -- the file must be saved as UTF-8\n", path, n);
                        cfg_errflag++;
                        break;
                }
        }
        free(line);
        fclose(f);
}


/*
 * The Parser hook - start parsing the control file
 * Returns true if parsing succeeded, otherwise false
 */
bool parse(char *controlfile) {
        assert(controlfile);

        if ((yyin = fopen(controlfile,"r")) == (FILE *)NULL) {
                Log_error("Cannot open the control file '%s' -- %s\n", controlfile, STRERROR);
                return false;
        }

        yyfile_free();
        currentfile = yyfile(controlfile);
        yylloc.file = currentfile;
        yylloc.line = 1;
        yyruleloc = yylloc;

        yyutf8(controlfile);

        available_statistics(&System_Info);

        /*
         * Creation of the global service list is synchronized
         */
        LOCK(Run.mutex)
        {
                preparse();
                yyparse();
                fclose(yyin);
                postparse();
        }
        END_LOCK;

        /*
         * Secure check the monitrc file. The run control file must have the
         * same uid as the REAL uid of this process, it must have permissions
         * no greater than 700 and it must not be a symbolic link.
         */
        if (! file_checkStat(controlfile, "control file", S_IRUSR|S_IWUSR|S_IXUSR))
                return false;

        return cfg_errflag == 0;
}


/* ----------------------------------------------------------------- Private */

        
static void yydeprecated(const char *s, ...) {
        assert(s);
        char *msg = NULL;
        va_list ap;
        va_start(ap, s);
        msg = Str_vcat(s, ap);
        va_end(ap);
        Log_warning("%s:%i: %s\n", yyruleloc.file, yyruleloc.line, msg);
        FREE(msg);
}
                

/*
 * Initialize objects used by the parser.
 */
static void preparse(void) {
        Service_List = tail = current = NULL;
        /* Set instance incarnation ID */
        time(&Run.incarnation);
        /* Reset lexer */
        buffer_stack_ptr            = 0;
        lineno                      = 1;
        /* Reset parser */
        Run.limits.sendExpectBuffer  = LIMIT_SENDEXPECTBUFFER;
        Run.limits.fileContentBuffer = LIMIT_FILECONTENTBUFFER;
        Run.limits.httpContentBuffer = LIMIT_HTTPCONTENTBUFFER;
        Run.limits.programOutput     = LIMIT_PROGRAMOUTPUT;
        Run.limits.networkTimeout    = LIMIT_NETWORKTIMEOUT;
        Run.limits.programTimeout    = LIMIT_PROGRAMTIMEOUT;
        Run.limits.stopTimeout       = LIMIT_STOPTIMEOUT;
        Run.limits.startTimeout      = LIMIT_STARTTIMEOUT;
        Run.limits.restartTimeout    = LIMIT_RESTARTTIMEOUT;
        Run.limits.execTimeout       = LIMIT_EXECTIMEOUT;
        Run.limits.shutdownTimeout   = LIMIT_SHUTDOWNTIMEOUT;
        Run.onreboot                 = Onreboot_Start;
        Run.mmonitcredentials        = NULL;
        Run.httpd.flags              = Httpd_Disabled | Httpd_Signature;
        Run.httpd.credentials        = NULL;
        memset(&(Run.httpd.socket), 0, sizeof(Run.httpd.socket));
        Run.mailserver_timeout       = LIMIT_NETWORKTIMEOUT;
        Run.eventlist_dir            = NULL;
        Run.eventlist_slots          = -1;
        Run.system                   = NULL;
        Run.needHeartBeat            = false;
        Run.mmonits                  = NULL;
        Run.maillist                 = NULL;
        Run.mailservers              = NULL;
        Run.MailFormat.from          = NULL;
        Run.MailFormat.replyto       = NULL;
        Run.MailFormat.subject       = NULL;
        Run.MailFormat.message       = NULL;
        depend_list                  = NULL;
        Run.flags |= Run_HandlerInit | Run_MmonitCredentials;
        for (int i = 0; i <= Handler_Max; i++)
                Run.handler_queue[i] = 0;

        /*
         * Initialize objects
         */
        reset_uidset();
        reset_gidset();
        reset_statusset();
        reset_sizeset();
        reset_nlinkset();
        reset_mailset();
        reset_sslset();
        _setSSLOptions(&(Run.ssl));
        reset_mailserverset();
        reset_mmonitset();
        reset_responsetimeset();
        reset_portset();
        reset_permset();
        reset_icmpset();
        reset_linkstatusset();
        reset_linkerrorset();
        reset_linkspeedset();
        reset_linksaturationset();
        reset_bandwidthset();
        reset_rateset(&rate);
        reset_rateset(&rate1);
        reset_rateset(&rate2);
        reset_filesystemset();
        reset_resourceset();
        reset_checksumset();
        reset_timestampset();
        reset_actionrateset();
}


/*
 * Validate a service, service group or host group name. Returns NULL if
 * this is a valid name (after trim), otherwise returns an error string
 * for the caller to report. A name is valid if it;
 * - Is not empty
 * - Is shorter than STRLEN bytes
 * - Is valid UTF-8
 * - Does not contain a control character nor a double quote
 * - Is not '.' or '..'
 */
static const char *_validateName(char *name) {
        Str_trim(name);
        if (STR_UNDEF(name))
                return "must not be empty";
        if (Str_ge(name, STRLEN))
                return "is too long -- the maximum is 255 bytes";
        if (! Str_isUTF8(name))
                return "must be valid UTF-8";
        for (const unsigned char *c = (const unsigned char *)name; *c; c++) {
                if (*c < 32 || *c == 127)
                        return "must not contain a control character";
                if (*c == '"')
                        return "must not contain a double quote";
        }
        if (IS(name, ".") || IS(name, ".."))
                return "must not be '.' or '..'";
        return NULL;
}


/*
 * Check that values are reasonable after parsing
 */
static void postparse(void) {
        if (cfg_errflag)
                return;

        yyruleloc.line = 0; // No statement is being read from here on

        /* Check that we do not start monit in daemon mode without having a poll time */
        if (Run.polltime <= 0 && ((Run.flags & Run_Daemon) || (Run.flags & Run_Foreground))) {
                yyerror2("Poll time is invalid or not defined. Please define poll time in the control file\nas a number (> 0) or use the -d option when starting monit");
        }

        if (Run.files.log)
                Run.flags |= Run_Log;

        /* Add the default general system service if not specified explicitly: service name default to hostname */
        if (! Run.system) {
                char hostname[STRLEN];
                if (gethostname(hostname, sizeof(hostname))) {
                        yyerror2("Cannot get system hostname -- please add 'check system <name>'");
                        return;
                }
                const char *error = _validateName(hostname);
                if (! error && strchr(hostname, '<'))
                        error = "must not contain '<'";
                if (error) {
                        yyerror2("'check system' not defined in control file, failed to add automatic configuration (the hostname cannot be the service name, which %s) -- please add 'check system <name>' manually", error);
                        return;
                }
                if (Service_exists(hostname)) {
                        yyerror2("'check system' not defined in control file, failed to add automatic configuration (service name %s is used already) -- please add 'check system <name>' manually", hostname);
                        return;
                }
                Run.system = createservice(Service_System, Str_dup(hostname), NULL, check_system);
                addservice(Run.system);
        }
        addeventaction(&(Run.system->action_MONIT_START), Action_Start, Action_Ignored);
        addeventaction(&(Run.system->action_MONIT_STOP), Action_Stop,  Action_Ignored);

        if (Run.mmonits) {
                if (Run.httpd.flags & Httpd_Net) {
                        if (Run.flags & Run_MmonitCredentials) {
                                Auth_T c;
                                for (c = Run.httpd.credentials; c; c = c->next) {
                                        if (c->digesttype == Digest_Cleartext && ! c->is_readonly) {
                                                Run.mmonitcredentials = c;
                                                break;
                                        }
                                }
                                if (! Run.mmonitcredentials)
                                        Log_warning("M/Monit registration with credentials enabled, but no suitable credentials found in monit configuration file -- please add 'allow user:password' option to 'set httpd' statement\n");
                        }
                } else if (Run.httpd.flags & Httpd_Unix) {
                        Log_warning("M/Monit enabled but Monit httpd is using unix socket -- please change 'set httpd' statement to use TCP port in order to be able to manage services on Monit\n");
                } else {
                        Log_warning("M/Monit enabled but no httpd allowed -- please add 'set httpd' statement\n");
                }
        }

        // Should Monit run with a heartbeat thread? It's also set to true if 'every cron' was parsed
        Run.needHeartBeat |= (Run.mmonits != NULL);

        /* Check the sanity of any dependency graph */
        check_depend();

#if defined HAVE_OPENSSL && defined OPENSSL_FIPS
        Ssl_setFipsMode(Run.flags & Run_FipsEnabled);
#endif

        Processor_setHttpPostLimit();
}


static bool _parseOutgoingAddress(char *ip, Outgoing_T *outgoing) {
        struct addrinfo *result, hints = {.ai_flags = AI_NUMERICHOST};
        int status = getaddrinfo(ip, NULL, &hints, &result);
        if (status == 0) {
                FREE(outgoing->ip);
                outgoing->ip = ip;
                outgoing->addrlen = result->ai_addrlen;
                memcpy(&(outgoing->addr), result->ai_addr, result->ai_addrlen);
                freeaddrinfo(result);
                return true;
        } else {
                yyerror2("IP address parsing failed for %s -- %s", ip, status == EAI_SYSTEM ? STRERROR : gai_strerror(status));
        }
        return false;
}


/*
 * Returns a new string with the name as one path segment of a URL, for
 * a link. Escapes what URL_escape() does and the characters with a
 * meaning in a URL, so only letters, digits and - . _ ~ are left as is
 */
static char *_urlEscapeName(const char *name) {
        StringBuffer_T sb = StringBuffer_create(64);
        for (const unsigned char *c = (const unsigned char *)name; *c; c++) {
                if (URL_isunsafe(*c) || strchr("!$&'()*+,/:;=?@", *c))
                        StringBuffer_append(sb, "%%%02X", *c);
                else
                        StringBuffer_append(sb, "%c", *c);
        }
        char *escaped = Str_dup(StringBuffer_toString(sb));
        StringBuffer_free(&sb);
        return escaped;
}


static char *_htmlEscapeName(const char *name) {
        StringBuffer_T sb = escapeHTML(StringBuffer_create(64), name);
        char *escaped = Str_dup(StringBuffer_toString(sb));
        StringBuffer_free(&sb);
        return escaped;
}


/*
 * Create a new service object, the current service
 */
static Service_T createservice(Service_Type type, char *name, char *value, State_Type (*check)(Service_T s)) {
        assert(name);

        check_name(name);
        // Also written as text in the XML for M/Monit, where a '<' ends it
        if (type == Service_System && strchr(name, '<'))
                yyerror2("The system service name must not contain '<'");

        NEW(current);
        current->type = type;
        switch (type) {
                case Service_Directory:
                        NEW(current->inf.directory);
                        break;
                case Service_Fifo:
                        NEW(current->inf.fifo);
                        break;
                case Service_File:
                        NEW(current->inf.file);
                        break;
                case Service_Filesystem:
                        NEW(current->inf.filesystem);
                        break;
                case Service_Net:
                        NEW(current->inf.net);
                        break;
                case Service_Process:
                        NEW(current->inf.process);
                        break;
                default:
                        break;
        }
        Service_resetInfo(current);

        if (type == Service_Program) {
                NEW(current->program);
                current->program->args = command;
                command = NULL;
                current->program->timeout = Run.limits.programTimeout;
        }

        /* Set default values */
        current->onrebootRestored = false;
        current->mode     = Monitor_Active;
        current->monitor  = Monitor_Init;
        current->onreboot = Run.onreboot;
        current->name     = name;
        current->name_urlescaped = _urlEscapeName(name);
        current->name_htmlescaped = _htmlEscapeName(name);
        current->check    = check;
        current->path     = value;

        /* Initialize general event handlers */
        addeventaction(&(current)->action_DATA,     Action_Alert,     Action_Alert);
        addeventaction(&(current)->action_EXEC,     Action_Alert,     Action_Alert);
        addeventaction(&(current)->action_INVALID,  Action_Restart,   Action_Alert);

        /* Initialize internal event handlers */
        addeventaction(&(current)->action_ACTION,       Action_Alert, Action_Ignored);

        gettimeofday(&current->collected, NULL);

        return current;
}


/*
 * Add a service object to the Service_List
 */
static void addservice(Service_T s) {
        assert(s);

        // Test sanity check
        switch (s->type) {
                case Service_Host:
                        // Verify that a remote service has a port or an icmp list
                        if (! s->portlist && ! s->icmplist) {
                                yyerror2("'check host %s' is incomplete: Please add a port or an icmp test", s->name);
                        }
                        break;
                case Service_Program:
                        // Verify that a program test has a status test
                        if (! s->statuslist && ! s->matchlist && ! s->outputchangelist) {
                                yyerror2("'check program %s' is incomplete: Please add a 'status' or 'content' test", s->name);
                        }
                        char program[PATH_MAX];
                        Str_copy(program, s->program->args->arg[0], sizeof(program));
                        // Require that the program exist before creating the Command object
                        if (File_isExecutable(program)) {
                                s->program->C = Command_new(program, NULL);
                                for (int i = 1; i < s->program->args->length; i++) {
                                        Command_appendArgument(s->program->C, s->program->args->arg[i]);
                                        snprintf(program + strlen(program), sizeof(program) - strlen(program) - 1, " %s", s->program->args->arg[i]);
                                }
                                s->path = Str_dup(program);
                                if (s->program->args->has_uid)
                                        Command_setUid(s->program->C, s->program->args->uid);
                                if (s->program->args->has_gid)
                                        Command_setGid(s->program->C, s->program->args->gid);
                                // Set environment
                                Command_setEnv(s->program->C, "MONIT_SERVICE", s->name);
                        } else {
                                yyerror2("A 'check program' statement requires the program to exist '%s'", program);
                        }
                        break;
                case Service_Net:
                        if (! s->linkstatuslist) {
                                // Add link status test if not defined
                                addeventaction(&(linkstatusset).action, Action_Alert, Action_Alert);
                                addlinkstatus(s, &linkstatusset);
                        }
                        if (! s->linkerrorlist) {
                                // Add link errors test if not defined
                                addeventaction(&(linkerrorset).action, Action_Alert, Action_Alert);
                                addlinkerror(s, &linkerrorset);
                        }
                        break;
                case Service_Filesystem:
                        if (! s->nonexistlist && ! s->existlist) {
                                // Add non-existence test if not defined
                                addeventaction(&(nonexistset).action, Action_Restart, Action_Alert);
                                addnonexist(&nonexistset);
                        }
                        if (! s->fsflaglist) {
                                // Add filesystem flags change test if not defined
                                addeventaction(&(fsflagset).action, Action_Alert, Action_Ignored);
                                addfsflag(&fsflagset);
                        }
                        break;
                case Service_Directory:
                case Service_Fifo:
                case Service_File:
                case Service_Process:
                        if (! s->nonexistlist && ! s->existlist) {
                                // Add existence test if not defined
                                addeventaction(&(nonexistset).action, Action_Restart, Action_Alert);
                                addnonexist(&nonexistset);
                        }
                        break;
                default:
                        break;
        }

        // No "every" statement was used, monitor each cycle
        if (s->every.type == Every_Initializing)
                s->every.type = Every_Cycle;

        /* Add the service to the end of the service list */
        if (tail != NULL) {
                tail->next = s;
                tail->next_conf = s;
        } else {
                Service_List = s;
                Service_List_Conf = s;
        }
        tail = s;
}


/*
 * Add entry to service group list
 */
static void addservicegroup(char *name) {
        ServiceGroup_T g;

        assert(name);

        const char *error = _validateName(name);
        if (error)
                yyerror2("Service group name %s", error);

        /* Check if service group with the same name is defined already */
        for (g = Service_Group_List; g; g = g->next)
                if (IS(g->name, name))
                        break;

        if (! g) {
                NEW(g);
                g->name = Str_dup(name);
                g->members = List_new();
                g->next = Service_Group_List;
                Service_Group_List = g;
        }

        List_append(g->members, current);
}


/*
 * Add entry to M/Monit hostgroup membership list
 */
static void addhostgroup(char *name) {
        const char *error = _validateName(name);
        if (error)
                yyerror2("Host group name %s", error);
        if (! mmonitset.hostgroups)
                mmonitset.hostgroups = List_new();
        List_append(mmonitset.hostgroups, name);
}


/*
 * Add a dependant entry to the current service dependant list
 */
static void adddependant(char *dependant) {
        Dependant_T d;

        assert(dependant);

        const char *error = _validateName(dependant);
        if (error)
                yyerror2("Service name %s", error);

        NEW(d);

        if (current->dependantlist)
                d->next = current->dependantlist;

        d->dependant = dependant;
        d->dependant_urlescaped = _urlEscapeName(dependant);
        d->dependant_htmlescaped = _htmlEscapeName(dependant);
        current->dependantlist = d;

}


/*
 * Add the address to the recipients of an alert statement, the last one first
 */
static Mail_T addrecipient(Mail_T recipients, char *address) {
        Mail_T m;
        for (m = recipients; m; m = m->next) {
                if (IS(m->to, address)) {
                        yyerror2("The statement has the address '%s' more than once", address);
                        FREE(address);
                        return recipients;
                }
        }
        NEW(m);
        m->to = address;
        m->next = recipients;
        return m;
}


/*
 * Give each recipient a copy of the statement's events, reminder and mail
 * format, and add them to the given mailinglist.
 */
static void addmail(Mail_T recipients, Mail_T f, Mail_T *l) {
        assert(recipients);

        Mail_T last = NULL;
        for (Mail_T m = recipients; m; m = m->next) {
                m->from     = f->from ? Address_copy(f->from) : NULL;
                m->replyto  = f->replyto ? Address_copy(f->replyto) : NULL;
                m->subject  = Str_dup(f->subject);
                m->message  = Str_dup(f->message);
                m->events   = f->events;
                m->reminder = f->reminder;
                last = m;
        }
        last->next = *l;
        *l = recipients;

        if (f->from)
                Address_free(&f->from);
        if (f->replyto)
                Address_free(&f->replyto);
        FREE(f->subject);
        FREE(f->message);
        reset_mailset();
}


/*
 * Add the given portset to the current service's portlist
 */
static void addport(Port_T *list, Port_T port) {
        assert(port);

        if (port->protocol->check == check_radius && port->type != Socket_Udp)
                yyerror2("Radius protocol test supports UDP only");

        Port_T p;
        NEW(p);
        p->is_available       = Connection_Init;
        p->check_invers       = port->check_invers;
        p->type               = port->type;
        p->socket             = port->socket;
        p->family             = port->family;
        p->action             = port->action;
        p->timeout            = port->timeout;
        p->retry              = port->retry;
        p->protocol           = port->protocol;
        p->hostname           = port->hostname;
        p->url_request        = port->url_request;
        p->outgoing           = port->outgoing;

        if (p->family == Socket_Unix) {
                p->target.unix.pathname = port->target.unix.pathname;
        } else {
                p->target.net.port = port->target.net.port;
                if (sslset.flags) {
#ifdef HAVE_OPENSSL
                        p->target.net.ssl.certificate.minimumDays = port->target.net.ssl.certificate.minimumDays;
                        if (sslset.flags && (starttls || p->target.net.port == 25 || p->target.net.port == 143 || p->target.net.port == 587))
                                sslset.flags = SSL_StartTLS;
                        _setSSLOptions(&(p->target.net.ssl.options));
#else
                        yyerror2("SSL check cannot be activated -- Monit was not built with SSL support");
#endif
                }
        }
        memcpy(&p->parameters, &port->parameters, sizeof(port->parameters));

        if (p->url_request && p->protocol->check != check_http)
                yyerror2("The 'content' option needs the HTTP protocol -- add 'protocol http' or 'protocol https' to the test");
        if (p->protocol->check == check_http) {
                if (p->parameters.http.checksum) {
                        cleanup_hash_string(p->parameters.http.checksum);
                        if (strlen(p->parameters.http.checksum) == 32)
                                p->parameters.http.hashtype = Hash_Md5;
                        else if (strlen(p->parameters.http.checksum) == 40)
                                p->parameters.http.hashtype = Hash_Sha1;
                        else if (strlen(p->parameters.http.checksum) == 64)
                                p->parameters.http.hashtype = Hash_Sha256;
                        else
                                yyerror2("invalid checksum [%s]", p->parameters.http.checksum);
                } else {
                        p->parameters.http.hashtype = Hash_Unknown;
                }
                if (! p->parameters.http.method) {
                        p->parameters.http.method = Http_Get;
                } else if (p->parameters.http.method == Http_Head) {
                        // Sanity check: if content or checksum test is used, the method Http_Head is not allowed, as we need the content
                        if ((p->url_request && p->url_request->regex) || p->parameters.http.checksum) {
                                yyerror2("if response content or checksum test is enabled, the HEAD method is not allowed");
                        }
                }
        } else if (p->protocol->check == check_mysql) {
                if (p->parameters.mysql.rsaChecksum) {
                        if (! p->parameters.mysql.username)
                                yyerror2("the rsakey checksum test requires credentials to be defined");
                        if (p->target.net.ssl.options.flags != SSL_Disabled)
                                yyerror2("the rsakey checksum test can be used just with unsecured mysql protocol");
                }
        }

        p->responsetime.limit    = responsetimeset.limit;
        p->responsetime.current  = responsetimeset.current;
        p->responsetime.operator = responsetimeset.operator;

        p->next = *list;
        *list = p;

        reset_sslset();
        reset_responsetimeset();
        reset_portset();

}


static void addhttpheader(Port_T port, char *header) {
        if (! port->parameters.http.headers) {
                port->parameters.http.headers = List_new();
        }
        if (Str_startsWith(header, "Connection:") && ! Str_sub(header, "close")) {
                yywarning2("We don't recommend setting the Connection header. Monit will always close the connection even if 'keep-alive' is set");
        }
        List_append(port->parameters.http.headers, header);
}


/*
 * Add a new resource object to the current service resource list
 */
static void addresource(Resource_T rr) {
        assert(rr);
        if (Run.flags & Run_ProcessEngineEnabled) {
                Resource_T r;
                NEW(r);
                r->resource_id = rr->resource_id;
                r->limit       = rr->limit;
                r->action      = rr->action;
                r->operator    = rr->operator;
                r->next        = current->resourcelist;
                current->resourcelist = r;
        } else {
                yywarning2("Cannot activate service check. The process status engine was disabled. On certain systems you must run monit as root to utilize this feature");
        }
        reset_resourceset();
}


/*
 * Add a new file object to the current service timestamp list
 */
static void addtimestamp(Timestamp_T ts) {
        assert(ts);

        Timestamp_T t;
        NEW(t);
        t->type         = ts->type;
        t->operator     = ts->operator;
        t->time         = ts->time;
        t->action       = ts->action;
        t->test_changes = ts->test_changes;

        t->next = current->timestamplist;
        current->timestamplist = t;

        reset_timestampset();
}


/*
 * Add a new object to the current service actionrate list
 */
static void addactionrate(ActionRate_T ar) {
        ActionRate_T a;

        assert(ar);

        if (ar->count > ar->cycle)
                yyerror2("The number of restarts must be less than poll cycles");
        if (ar->count <= 0 || ar->cycle <= 0)
                yyerror2("Zero or negative values not allowed in an action rate statement");

        NEW(a);
        a->count  = ar->count;
        a->cycle  = ar->cycle;
        a->action = ar->action;

        a->next = current->actionratelist;
        current->actionratelist = a;

        reset_actionrateset();
}



/*
 * Add a new Size object to the current service size list
 */
static void addsize(Size_T ss) {
        Size_T s;
        struct stat buf;

        assert(ss);

        NEW(s);
        s->operator     = ss->operator;
        s->size         = ss->size;
        s->action       = ss->action;
        s->test_changes = ss->test_changes;
        /* Get the initial size for future comparison, if the file exists */
        if (s->test_changes) {
                s->initialized = ! stat(current->path, &buf);
                if (s->initialized)
                        s->size = (unsigned long long)buf.st_size;
        }

        s->next = current->sizelist;
        current->sizelist = s;

        reset_sizeset();
}


/*
 * Add a new NLink object to the current service nlink list
 */
static void addnlink(NLink_T ss) {
        NLink_T s;
        struct stat buf;
    
        assert(ss);
    
        NEW(s);
        s->operator     = ss->operator;
        s->nlink        = ss->nlink;
        s->action       = ss->action;
        s->test_changes = ss->test_changes;
        /* Get the initial size for future comparison */
        if (s->test_changes) {
                s->initialized = ! stat(current->path, &buf);
                if (s->initialized)
                        s->nlink = (unsigned long long)buf.st_nlink;
        }
    
        s->next = current->nlinklist;
        current->nlinklist = s;
    
        reset_nlinkset();
}


/*
 * Add a new Uptime object to the current service uptime list
 */
static void adduptime(Uptime_T uu) {
        Uptime_T u;

        assert(uu);

        NEW(u);
        u->operator = uu->operator;
        u->uptime = uu->uptime;
        u->action = uu->action;

        u->next = current->uptimelist;
        current->uptimelist = u;

        reset_uptimeset();
}


/*
 * Add a new Pid object to the current service pid list
 */
static void addpid(Pid_T pp) {
        assert(pp);

        Pid_T p;
        NEW(p);
        p->action = pp->action;

        p->next = current->pidlist;
        current->pidlist = p;

        reset_pidset();
}


/*
 * Add a new PPid object to the current service ppid list
 */
static void addppid(Pid_T pp) {
        assert(pp);

        Pid_T p;
        NEW(p);
        p->action = pp->action;

        p->next = current->ppidlist;
        current->ppidlist = p;

        reset_ppidset();
}


/*
 * Add a new Fsflag object to the current service fsflag list
 */
static void addfsflag(FsFlag_T ff) {
        assert(ff);

        FsFlag_T f;
        NEW(f);
        f->action = ff->action;

        f->next = current->fsflaglist;
        current->fsflaglist = f;

        reset_fsflagset();
}


/*
 * Add a new Nonexist object to the current service list
 */
static void addnonexist(NonExist_T ff) {
        assert(ff);

        NonExist_T f;
        NEW(f);
        f->action = ff->action;

        f->next = current->nonexistlist;
        current->nonexistlist = f;

        reset_nonexistset();
}


static void addexist(Exist_T rule) {
        assert(rule);
        Exist_T r;
        NEW(r);
        r->action = rule->action;
        r->next = current->existlist;
        current->existlist = r;
        reset_existset();
}


/*
 * Set Checksum object in the current service
 */
static void addchecksum(Checksum_T cs) {
        assert(cs);

        if (current->checksum) {
                yyerror2("The service has more than one 'checksum' test");
                reset_checksumset();
                return;
        }

        cs->initialized = true;

        if (STR_UNDEF(cs->hash)) {
                if (cs->type == Hash_Unknown)
                        cs->type = Hash_Default;
                if (! (Checksum_getChecksum(current->path, cs->type, cs->hash, sizeof(cs->hash)))) {
                        /* If the file doesn't exist, set dummy value */
                        if (cs->type == Hash_Md5)
                                snprintf(cs->hash, sizeof(cs->hash), "00000000000000000000000000000000");
                        else if (cs->type == Hash_Sha1)
                                snprintf(cs->hash, sizeof(cs->hash), "0000000000000000000000000000000000000000");
                        else if (cs->type == Hash_Sha256)
                                snprintf(cs->hash, sizeof(cs->hash), "0000000000000000000000000000000000000000000000000000000000000000");
                        cs->initialized = false;
                        yywarning2("Cannot compute a checksum for file %s", current->path);
                }
        }

        int len = cleanup_hash_string(cs->hash);
        if (cs->type == Hash_Unknown) {
                if (len == 32) {
                        cs->type = Hash_Md5;
                } else if (len == 40) {
                        cs->type = Hash_Sha1;
                } else if (len == 64) {
                        cs->type = Hash_Sha256;
                } else {
                        yyerror2("Unknown checksum type [%s] for file %s", cs->hash, current->path);
                        reset_checksumset();
                        return;
                }
        } else if ((cs->type == Hash_Md5 && len != 32) || (cs->type == Hash_Sha1 && len != 40)) {
                yyerror2("Invalid checksum [%s] for file %s", cs->hash, current->path);
                reset_checksumset();
                return;
        }

        Checksum_T c;
        NEW(c);
        c->type         = cs->type;
        c->test_changes = cs->test_changes;
        c->initialized  = cs->initialized;
        c->action       = cs->action;
        snprintf(c->hash, sizeof(c->hash), "%s", cs->hash);

        current->checksum = c;

        reset_checksumset();

}


/*
 * Set Perm object in the current service
 */
static void addperm(Perm_T ps) {
        assert(ps);

        if (current->perm) {
                yyerror2("The service has more than one 'permission' test");
                reset_permset();
                return;
        }

        Perm_T p;
        NEW(p);
        p->action = ps->action;
        p->test_changes = ps->test_changes;
        if (p->test_changes) {
                if (! File_exist(current->path))
                        DEBUG("The path '%s' used in the PERMISSION statement refer to a non-existing object\n", current->path);
                else if ((p->perm = File_mod(current->path)) < 0)
                        yyerror2("Cannot get the permissions of '%s'", current->path);
                else
                        p->perm &= 07777;
        } else {
                p->perm = ps->perm;
        }
        current->perm = p;
        reset_permset();
}


static void addlinkstatus(Service_T s, LinkStatus_T L) {
        assert(L);

        LinkStatus_T l;

        // Sanity check: we don't support link up/down tests mix
        for (l = s->linkstatuslist; l; l = l->next) {
                if (l->check_invers != L->check_invers)
                        yyerror2("Mixing link up and down tests is not supported");
        }
                        
        if (L->check_invers)
                s->inverseStatus = true;

        NEW(l);
        l->check_invers = L->check_invers;
        l->action = L->action;

        l->next = s->linkstatuslist;
        s->linkstatuslist = l;

        reset_linkstatusset();
}


static void addlinkerror(Service_T s, LinkError_T L) {
        assert(L);

        LinkError_T l;
        NEW(l);
        l->action = L->action;

        l->next = s->linkerrorlist;
        s->linkerrorlist = l;

        reset_linkerrorset();
}


static void addlinkspeed(Service_T s, LinkSpeed_T L) {
        assert(L);

        LinkSpeed_T l;
        NEW(l);
        l->action = L->action;

        l->next = s->linkspeedlist;
        s->linkspeedlist = l;

        reset_linkspeedset();
}


static void addlinksaturation(Service_T s, LinkSaturation_T L) {
        assert(L);

        LinkSaturation_T l;
        NEW(l);
        l->operator = L->operator;
        l->limit = L->limit;
        l->action = L->action;

        l->next = s->linksaturationlist;
        s->linksaturationlist = l;

        reset_linksaturationset();
}


/*
 * Return Bandwidth object
 */
static void addbandwidth(Bandwidth_T *list, Bandwidth_T b) {
        assert(list);
        assert(b);

        if (b->rangecount * b->range > 24 * Time_Hour) {
                yyerror2("Maximum range for total test is 24 hours");
        } else if (b->range == Time_Minute && b->rangecount > 60) {
                yyerror2("Maximum value for [minute(s)] unit is 60");
        } else if (b->range == Time_Hour && b->rangecount > 24) {
                yyerror2("Maximum value for [hour(s)] unit is 24");
        } else if (b->range == Time_Day && b->rangecount > 1) {
                yyerror2("Maximum value for [day(s)] unit is 1");
        } else {
                if (b->range == Time_Day) {
                        // translate last day -> last 24 hours
                        b->rangecount = 24;
                        b->range = Time_Hour;
                }
                Bandwidth_T bandwidth;
                NEW(bandwidth);
                bandwidth->operator = b->operator;
                bandwidth->limit = b->limit;
                bandwidth->rangecount = b->rangecount;
                bandwidth->range = b->range;
                bandwidth->action = b->action;
                bandwidth->next = *list;
                *list = bandwidth;
        }
        reset_bandwidthset();
}


static void appendmatch(Match_T *list, Match_T item) {
        if (*list) {
                /* Find the end of the list (keep the same patterns order as in the config file) */
                Match_T last;
                for (last = *list; last->next; last = last->next)
                        ;
                last->next = item;
        } else {
                *list = item;
        }
}


/*
 * Set Match object in the current service
 */
static void addmatch(Match_T ms, int actionnumber, int linenumber) {
        Match_T m;

        assert(ms);

        NEW(m);
        NEW(m->regex_comp);

        m->match_string = ms->match_string;
        m->match_path   = ms->match_path ? Str_dup(ms->match_path) : NULL;
        m->action       = ms->action;
        m->not          = ms->not;
        m->ignore       = ms->ignore;
        m->next         = NULL;

        addeventaction(&(m->action), actionnumber, Action_Ignored);

        int reg_return = regcomp(m->regex_comp, ms->match_string, REG_NOSUB|REG_EXTENDED);

        if (reg_return != 0) {
                char errbuf[STRLEN];
                regerror(reg_return, m->regex_comp, errbuf, STRLEN);
                if (m->match_path != NULL)
                        yyerror2("Regex '%s' parsing error: %s on line %i of '%s'", ms->match_string, errbuf, linenumber, m->match_path);
                else
                        yyerror2("Regex '%s' parsing error: %s", ms->match_string, errbuf);
        }
        appendmatch(m->ignore ? &current->matchignorelist : &current->matchlist, m);
}


static void addmatchpath(Match_T ms, Action_Type actionnumber) {
        assert(ms->match_path);

        FILE *handle = fopen(ms->match_path, "r");
        if (handle == NULL) {
                yyerror2("Cannot read regex match file (%s)", ms->match_path);
                return;
        }

        // The addeventaction() called from addmatch() will reset the command1 to NULL, but we need to duplicate the command for each line, thus need to save it here
        command_t savecommand = (actionnumber == Action_Exec && command1) ? copycommand(command1) : NULL;

        for (int linenumber = 1; ! feof(handle); linenumber++) {
                char buf[2048];

                if (! fgets(buf, sizeof(buf), handle))
                        continue;

                size_t len = strlen(buf);

                if (len == 0 || buf[0] == '\n')
                        continue;

                if (buf[len - 1] == '\n')
                        buf[len - 1] = 0;

                ms->match_string = Str_dup(buf);

                if (actionnumber == Action_Exec) {
                        if (command1 == NULL) {
                                assert(savecommand);
                                command1 = copycommand(savecommand);
                        }
                }

                addmatch(ms, actionnumber, linenumber);
        }
        if (actionnumber == Action_Exec && savecommand)
                gccmd(&savecommand);

        fclose(handle);
}


/*
 * Set output change object in the current service
 */
static void addoutputchange(bool check_invers, Action_Type failed, Action_Type succeeded) {
        OutputChange_T outputchange;

        NEW(outputchange);
        addeventaction(&(outputchange->action), failed, succeeded);
        outputchange->previous = NULL;
        outputchange->check_invers = check_invers;

        outputchange->next = current->outputchangelist;
        current->outputchangelist = outputchange;
}


/*
 * Set exit status test object in the current service
 */
static void addstatus(Status_T status) {
        Status_T s;
        assert(status);
        NEW(s);
        s->initialized = status->initialized;
        s->return_value = status->return_value;
        s->operator = status->operator;
        s->action = status->action;
        s->next = current->statuslist;
        current->statuslist = s;

        reset_statusset();
}


/*
 * Set Uid object in the current service
 */
static void adduid(Uid_T *uid, const char *name, Uid_T u) {
        assert(u);

        if (*uid) {
                yyerror2("The service has more than one '%s' test", name);
                reset_uidset();
                return;
        }

        NEW(*uid);
        (*uid)->uid = u->uid;
        (*uid)->action = u->action;
        reset_uidset();
}


/*
 * Set Gid object in the current service
 */
static void addgid(Gid_T g) {
        assert(g);

        if (current->gid) {
                yyerror2("The service has more than one 'gid' test");
                reset_gidset();
                return;
        }

        Gid_T gid;
        NEW(gid);
        gid->gid = g->gid;
        gid->action = g->action;
        current->gid = gid;
        reset_gidset();
}


/*
 * Add a new filesystem to the current service's filesystem list
 */
static void addfilesystem(FileSystem_T ds) {
        FileSystem_T dev;

        assert(ds);

        NEW(dev);
        dev->resource           = ds->resource;
        dev->operator           = ds->operator;
        dev->limit_absolute     = ds->limit_absolute;
        dev->limit_percent      = ds->limit_percent;
        dev->action             = ds->action;

        dev->next               = current->filesystemlist;
        current->filesystemlist = dev;

        reset_filesystemset();

}


/*
 * Add a new icmp object to the current service's icmp list
 */
static void addicmp(Icmp_T is) {
        Icmp_T icmp;

        assert(is);

        NEW(icmp);
        icmp->family        = is->family;
        icmp->type          = is->type;
        icmp->size          = is->size;
        icmp->count         = is->count;
        icmp->timeout       = is->timeout;
        icmp->action        = is->action;
        icmp->outgoing      = is->outgoing;
        icmp->check_invers  = is->check_invers;
        icmp->is_available  = Connection_Init;

        icmp->responsetime.limit    = responsetimeset.limit;
        icmp->responsetime.current  = responsetimeset.current;
        icmp->responsetime.operator = responsetimeset.operator;

        icmp->next          = current->icmplist;
        current->icmplist   = icmp;

        reset_responsetimeset();
        reset_icmpset();
}


/*
 * Set EventAction object
 */
static void addeventaction(EventAction_T *_ea, Action_Type failed, Action_Type succeeded) {
        EventAction_T ea;

        assert(_ea);

        NEW(ea);
        NEW(ea->failed);
        NEW(ea->succeeded);

        ea->failed->id = failed;
        ea->failed->repeat = repeat1;
        ea->failed->count = rate1.count;
        ea->failed->cycles = rate1.cycles;
        if (failed == Action_Exec) {
                assert(command1);
                ea->failed->exec = command1;
                command1 = NULL;
        }

        ea->succeeded->id = succeeded;
        ea->succeeded->repeat = repeat2;
        ea->succeeded->count = rate2.count;
        ea->succeeded->cycles = rate2.cycles;
        if (succeeded == Action_Exec) {
                assert(command2);
                ea->succeeded->exec = command2;
                command2 = NULL;
        }
        *_ea = ea;
        reset_rateset(&rate);
        reset_rateset(&rate1);
        reset_rateset(&rate2);
        repeat = repeat1 = repeat2 = 0;
}


/*
 * Add a generic protocol handler to
 */
static void addgeneric(Port_T port, char *send, char *expect) {
        Generic_T g = port->parameters.generic.sendexpect;
        if (! g) {
                NEW(g);
                port->parameters.generic.sendexpect = g;
        } else {
                while (g->next)
                        g = g->next;
                NEW(g->next);
                g = g->next;
        }
        if (send) {
                g->send = send;
                g->expect = NULL;
        } else if (expect) {
                int reg_return;
                NEW(g->expect);
                reg_return = regcomp(g->expect, expect, REG_NOSUB|REG_EXTENDED);
                if (reg_return != 0) {
                        char errbuf[STRLEN];
                        regerror(reg_return, g->expect, errbuf, STRLEN);
                        yyerror2("Regex '%s' parsing error: %s", expect, errbuf);
                }
                FREE(expect);
                g->send = NULL;
        }
}


/*
 * Add the current command object to the current service object's
 * start or stop program.
 */
static void addcommand(int what, unsigned int cmdtimeout) {
        command_t *program = NULL;
        const char *name = NULL;

        switch (what) {
                case START:   program = &(current->start);   name = "start";   break;
                case STOP:    program = &(current->stop);    name = "stop";    break;
                case RESTART: program = &(current->restart); name = "restart"; break;
        }
        if (*program) {
                yyerror2("The service has more than one '%s program' statement", name);
                gccmd(&command);
        } else {
                command->timeout = cmdtimeout;
                *program = command;
                command = NULL;
        }
}


/*
 * Add a new argument to the argument list
 */
static void addargument(char *argument) {

        assert(argument);

        if (! command) {
                check_exec(argument);
                NEW(command);
        }

        if (command->length + 1 >= ARGMAX) {
                yyerror2("Exceeded maximum number of program arguments");
                FREE(argument);
        } else {
                command->arg[command->length++] = argument;
                command->arg[command->length] = NULL;
        }
}


/*
 * Setup a url request for the current port object
 */
static void prepare_urlrequest(URL_T U) {

        assert(U);

        /* Only the HTTP protocol is supported for URLs currently. See also the lexer if this is to be changed in the future */
        portset.protocol = Protocol_get(Protocol_HTTP);

        if (urlrequest == NULL)
                NEW(urlrequest);
        urlrequest->url = U;
        portset.hostname = Str_dup(U->hostname);
        portset.target.net.port = U->port;
        portset.url_request = urlrequest;
        portset.type = Socket_Tcp;
        portset.parameters.http.request = Str_cat("%s%s%s", U->path, U->query ? "?" : "", U->query ? U->query : "");
        if (IS(U->protocol, "https"))
                sslset.flags = SSL_Enabled;
}


/*
 * Set the url request for a port
 */
static void  seturlrequest(int operator, char *regex) {

        assert(regex);

        if (! urlrequest)
                NEW(urlrequest);
        if (urlrequest->regex) {
                yyerror2("The test has more than one 'content' -- write each 'content' in a test of its own");
                return;
        }
        urlrequest->operator = operator;
        int reg_return;
        NEW(urlrequest->regex);
        reg_return = regcomp(urlrequest->regex, regex, REG_NOSUB|REG_EXTENDED);
        if (reg_return != 0) {
                char errbuf[STRLEN];
                regerror(reg_return, urlrequest->regex, errbuf, STRLEN);
                yyerror2("Regex '%s' parsing error: %s", regex, errbuf);
        }
}


/*
 * Add a new data recipient server to the mmonit server list
 */
static void addmmonit(Mmonit_T mmonit) {
        assert(mmonit->url);

        Mmonit_T c;
        NEW(c);
        c->url = mmonit->url;
        c->compress = MmonitCompress_Init;
        _setSSLOptions(&(c->ssl));
        if (IS(c->url->protocol, "https")) {
#ifdef HAVE_OPENSSL
                c->ssl.flags = SSL_Enabled;
#else
                yyerror2("SSL check cannot be activated -- SSL disabled");
#endif
        }
        c->timeout = mmonit->timeout;
        c->hostgroups = mmonit->hostgroups;
        c->next = NULL;

        if (Run.mmonits) {
                Mmonit_T C;
                for (C = Run.mmonits; C->next; C = C->next)
                        /* Empty */ ;
                C->next = c;
        } else {
                Run.mmonits = c;
        }
        reset_sslset();
        reset_mmonitset();
}


/*
 * Add a new smtp server to the mail server list
 */
static void addmailserver(MailServer_T mailserver) {

        MailServer_T s;

        assert(mailserver->host);

        NEW(s);
        s->host        = mailserver->host;
        s->port        = mailserver->port;
        s->username    = mailserver->username;
        s->password    = mailserver->password;

        if (sslset.flags && (mailserver->port == 25 || mailserver->port == 587))
                sslset.flags = SSL_StartTLS;
        _setSSLOptions(&(s->ssl));

        s->next = NULL;

        if (Run.mailservers) {
                MailServer_T l;
                for (l = Run.mailservers; l->next; l = l->next)
                        /* empty */;
                l->next = s;
        } else {
                Run.mailservers = s;
        }
        reset_mailserverset();
}


/*
 * Return uid if found on the system. If the parameter user is NULL
 * the uid parameter is used for looking up the user id on the system,
 * otherwise the user parameter is used.
 */
static uid_t get_uid(char *user, uid_t uid) {
        char buf[4096];
        struct passwd pwd, *result = NULL;
        if (user) {
                if (getpwnam_r(user, &pwd, buf, sizeof(buf), &result) != 0 || ! result) {
                        yyerror2("Requested user '%s' not found on the system", user);
                        return(0);
                }
        } else {
                if (getpwuid_r(uid, &pwd, buf, sizeof(buf), &result) != 0 || ! result) {
                        yyerror2("Requested uid %d not found on the system", (int)uid);
                        return(0);
                }
        }
        return(pwd.pw_uid);
}


/*
 * Return gid if found on the system. If the parameter group is NULL
 * the gid parameter is used for looking up the group id on the system,
 * otherwise the group parameter is used.
 */
static gid_t get_gid(char *group, gid_t gid) {
        struct group *grd;

        if (group) {
                grd = getgrnam(group);

                if (! grd) {
                        yyerror2("Requested group '%s' not found on the system", group);
                        return(0);
                }

        } else {

                if (! (grd = getgrgid(gid))) {
                        yyerror2("Requested gid %d not found on the system", (int)gid);
                        return(0);
                }

        }

        return(grd->gr_gid);

}


/*
 * Add a new user id to the current command object.
 */
static void addeuid(uid_t uid) {
        if (! getuid()) {
                command->has_uid = true;
                command->uid = uid;
        } else {
                yyerror2("UID statement requires root privileges");
        }
}


/*
 * Add a new group id to the current command object.
 */
static void addegid(gid_t gid) {
        if (! getuid()) {
                command->has_gid = true;
                command->gid = gid;
        } else {
                yyerror2("GID statement requires root privileges");
        }
}


/*
 * Reset the logfile if changed
 */
static void setlogfile(char *logfile) {
        if (Run.files.log) {
                if (IS(Run.files.log, logfile)) {
                        FREE(logfile);
                        return;
                } else {
                        FREE(Run.files.log);
                }
        }
        Run.files.log = logfile;
}


/*
 * Reset the pidfile if changed
 */
static void setpidfile(char *pidfile) {
        if (Run.files.pidfile) {
                if (IS(Run.files.pidfile, pidfile)) {
                        FREE(pidfile);
                        return;
                } else {
                        FREE(Run.files.pidfile);
                        Run.files.pidfile_changed = true;
                }
        }
        Run.files.pidfile = pidfile;
}


/*
 * Reset the idfile if changed
 */
static void setidfile(char *idfile) {
        if (Run.files.id) {
                if (IS(Run.files.id, idfile)) {
                        FREE(idfile);
                        return;
                } else {
                        FREE(Run.files.id);
                }
        }
        Run.files.id = idfile;
}


/*
 * Reset the statefile if changed
 */
static void setstatefile(char *statefile) {
        if (Run.files.state) {
                if (IS(Run.files.state, statefile)) {
                        FREE(statefile);
                        return;
                } else {
                        FREE(Run.files.state);
                }
        }
        Run.files.state = statefile;
}


/*
 * Read a apache htpasswd file and add credentials found for username
 */
static void addhtpasswdentry(char *filename, char *username, Digest_Type dtype) {
        char *ht_username = NULL;
        char *ht_passwd = NULL;
        char buf[STRLEN];
        FILE *handle = NULL;
        int credentials_added = 0;
        char realpath[PATH_MAX] = {};
        char *path = filename;

        assert(filename);

        // Resolve a relative htpasswd path to its canonical absolute path (this also verifies that the path exists)
        if (filename[0] != SEPARATOR_CHAR) {
                path = File_realPath(filename, realpath);
                if (! path) {
                        yyerror2("Error getting path for the htpasswd file '%s' -- %s", filename, STRERROR);
                        return;
                }
        }
        if (! File_isFile(path)) {
                yyerror2("The htpasswd file '%s' is not a file", path);
                return;
        }

        if (! (handle = fopen(path, "r"))) {
                if (username)
                        yyerror2("Cannot read htpasswd (%s) for user %s", path, username);
                else
                        yyerror2("Cannot read htpasswd (%s)", path);
                return;
        }

        while (! feof(handle)) {
                char *colonindex = NULL;

                if (! fgets(buf, STRLEN, handle))
                        continue;

                Str_rtrim(buf);
                Str_curtail(buf, "#");

                if (NULL == (colonindex = strchr(buf, ':')))
                continue;

                ht_passwd = Str_dup(colonindex+1);
                *colonindex = '\0';

                /* In case we have a file in /etc/passwd or /etc/shadow style we
                 *  want to remove ":.*$" and Crypt and MD5 hashed dont have a colon
                 */

                if ((NULL != (colonindex = strchr(ht_passwd, ':'))) && (dtype != Digest_Cleartext))
                        *colonindex = '\0';

                ht_username = Str_dup(buf);

                if (username == NULL) {
                        if (addcredentials(ht_username, ht_passwd, dtype, false))
                                credentials_added++;
                } else if (Str_cmp(username, ht_username) == 0)  {
                        if (addcredentials(ht_username, ht_passwd, dtype, false))
                                credentials_added++;
                } else {
                        FREE(ht_passwd);
                        FREE(ht_username);
                }
        }

        if (credentials_added == 0) {
                if (username == NULL)
                        yywarning2("htpasswd file (%s) has no usable credentials", path);
                else
                        yywarning2("htpasswd file (%s) has no usable credentials for user %s", path, username);
        }
        fclose(handle);
}


#ifdef HAVE_LIBPAM
static void addpamauth(char* groupname, int readonly) {
        Auth_T prev = NULL;

        assert(groupname);

        if (! Run.httpd.credentials)
                NEW(Run.httpd.credentials);

        Auth_T c = Run.httpd.credentials;
        do {
                if (c->groupname != NULL && IS(c->groupname, groupname)) {
                        yywarning2("PAM group %s was added already, entry ignored", groupname);
                        FREE(groupname);
                        return;
                }
                prev = c;
                c = c->next;
        } while (c != NULL);

        NEW(prev->next);
        c = prev->next;

        c->next        = NULL;
        c->uname       = NULL;
        c->passwd      = NULL;
        c->groupname   = groupname;
        c->digesttype  = Digest_Pam;
        c->is_readonly = readonly;

        DEBUG("Adding PAM group '%s'\n", groupname);

        return;
}
#endif


/*
 * Add Basic Authentication credentials
 */
static bool addcredentials(char *uname, char *passwd, Digest_Type dtype, bool readonly) {
        Auth_T c;

        assert(uname);
        assert(passwd);

        if (! Run.httpd.credentials) {
                NEW(Run.httpd.credentials);
                c = Run.httpd.credentials;
        } else {
                if (Util_getUserCredentials(uname) != NULL) {
                        yywarning2("Credentials for user %s were already added, entry ignored", uname);
                        FREE(uname);
                        FREE(passwd);
                        return false;
                }
                c = Run.httpd.credentials;
                while (c->next != NULL)
                        c = c->next;
                NEW(c->next);
                c = c->next;
        }

        c->next        = NULL;
        c->uname       = uname;
        c->passwd      = passwd;
        c->groupname   = NULL;
        c->digesttype  = dtype;
        c->is_readonly = readonly;

        DEBUG("Adding credentials for user '%s'\n", uname);

        return true;

}


/*
 * Set the syslog and the facilities to be used
 */
static void setsyslog(char *facility) {

        if (! Run.files.log || ihp.logfile) {
                ihp.logfile = true;
                setlogfile(Str_dup("syslog"));
                Run.flags |= Run_UseSyslog;
                Run.flags |= Run_Log;
        }

        if (facility) {
                if (IS(facility,"log_local0"))
                        Run.facility = LOG_LOCAL0;
                else if (IS(facility, "log_local1"))
                        Run.facility = LOG_LOCAL1;
                else if (IS(facility, "log_local2"))
                        Run.facility = LOG_LOCAL2;
                else if (IS(facility, "log_local3"))
                        Run.facility = LOG_LOCAL3;
                else if (IS(facility, "log_local4"))
                        Run.facility = LOG_LOCAL4;
                else if (IS(facility, "log_local5"))
                        Run.facility = LOG_LOCAL5;
                else if (IS(facility, "log_local6"))
                        Run.facility = LOG_LOCAL6;
                else if (IS(facility, "log_local7"))
                        Run.facility = LOG_LOCAL7;
                else if (IS(facility, "log_daemon"))
                        Run.facility = LOG_DAEMON;
                else if (IS(facility, "log_user"))
                        Run.facility = LOG_USER;
                else
                        yyerror2("Invalid syslog facility '%s'", facility);
        } else {
                Run.facility = LOG_USER;
        }

}


/*
 * Reset the current sslset for reuse
 */
static void reset_sslset(void) {
        memset(&sslset, 0, sizeof(struct SslOptions_T));
        sslset.version = sslset.verify = sslset.allowSelfSigned = -1;
        starttls = false;
}


/*
 * Reset the current mailset for reuse
 */
static void reset_mailset(void) {
        memset(&mailset, 0, sizeof(struct Mail_T));
}


/*
 * Reset the mailserver set to default values
 */
static void reset_mailserverset(void) {
        memset(&mailserverset, 0, sizeof(struct MailServer_T));
        mailserverset.port = PORT_SMTP;
}


/*
 * Reset the mmonit set to default values
 */
static void reset_mmonitset(void) {
        memset(&mmonitset, 0, sizeof(struct Mmonit_T));
        mmonitset.timeout = Run.limits.networkTimeout;
}


/*
 * Reset the Port set to default values
 */
static void reset_portset(void) {
        memset(&portset, 0, sizeof(struct Port_T));
        portset.check_invers = false;
        portset.socket = -1;
        portset.type = Socket_Tcp;
        portset.family = Socket_Ip;
        portset.timeout = Run.limits.networkTimeout;
        portset.retry = 1;
        portset.protocol = Protocol_get(Protocol_DEFAULT);
        protocolset = false;
        certificatevalidset = false;
        urlrequest = NULL;
}


/*
 * Reset the Proc set to default values
 */
static void reset_resourceset(void) {
        resourceset.resource_id = 0;
        resourceset.limit = 0;
        resourceset.action = NULL;
        resourceset.operator = Operator_Equal;
}


/*
 * Reset the Timestamp set to default values
 */
static void reset_timestampset(void) {
        timestampset.type = Timestamp_Default;
        timestampset.operator = Operator_Equal;
        timestampset.time = 0;
        timestampset.test_changes = false;
        timestampset.initialized = false;
        timestampset.action = NULL;
}


/*
 * Reset the ActionRate set to default values
 */
static void reset_actionrateset(void) {
        actionrateset.count = 0;
        actionrateset.cycle = 0;
        actionrateset.action = NULL;
}


/*
 * Reset the Size set to default values
 */
static void reset_sizeset(void) {
        sizeset.operator = Operator_Equal;
        sizeset.size = 0;
        sizeset.test_changes = false;
        sizeset.action = NULL;
}


/*
 * Reset the NLink set to default values
 */
static void reset_nlinkset(void) {
        nlinkset.operator = Operator_Equal;
        nlinkset.nlink = 0;
        nlinkset.test_changes = false;
        nlinkset.action = NULL;
}


/*
 * Reset the Uptime set to default values
 */
static void reset_uptimeset(void) {
        uptimeset.operator = Operator_Equal;
        uptimeset.uptime = 0;
        uptimeset.action = NULL;
}


static void reset_responsetimeset(void) {
        responsetimeset.operator = Operator_Less;
        responsetimeset.current = 0.;
        responsetimeset.limit = -1.;
}


static void reset_linkstatusset(void) {
        linkstatusset.check_invers = false;
        linkstatusset.action = NULL;
}


static void reset_linkerrorset(void) {
        linkerrorset.action = NULL;
}


static void reset_linkspeedset(void) {
        linkspeedset.action = NULL;
}


static void reset_linksaturationset(void) {
        linksaturationset.limit = 0.;
        linksaturationset.operator = Operator_Equal;
        linksaturationset.action = NULL;
}


/*
 * Reset the Bandwidth set to default values
 */
static void reset_bandwidthset(void) {
        bandwidthset.operator = Operator_Equal;
        bandwidthset.limit = 0ULL;
        bandwidthset.action = NULL;
}


/*
 * Reset the Pid set to default values
 */
static void reset_pidset(void) {
        pidset.action = NULL;
}


/*
 * Reset the PPid set to default values
 */
static void reset_ppidset(void) {
        ppidset.action = NULL;
}


/*
 * Reset the Fsflag set to default values
 */
static void reset_fsflagset(void) {
        fsflagset.action = NULL;
}


/*
 * Reset the Nonexist set to default values
 */
static void reset_nonexistset(void) {
        nonexistset.action = NULL;
}


static void reset_existset(void) {
        existset.action = NULL;
}


/*
 * Reset the Checksum set to default values
 */
static void reset_checksumset(void) {
        checksumset.type         = Hash_Unknown;
        checksumset.test_changes = false;
        checksumset.action       = NULL;
        *checksumset.hash        = 0;
}


/*
 * Reset the Perm set to default values
 */
static void reset_permset(void) {
        permset.test_changes = false;
        permset.perm = 0;
        permset.action = NULL;
}


/*
 * Reset the Status set to default values
 */
static void reset_statusset(void) {
        statusset.initialized = false;
        statusset.return_value = 0;
        statusset.operator = Operator_Equal;
        statusset.action = NULL;
}


/*
 * Reset the Uid set to default values
 */
static void reset_uidset(void) {
        uidset.uid = 0;
        uidset.action = NULL;
}


/*
 * Reset the Gid set to default values
 */
static void reset_gidset(void) {
        gidset.gid = 0;
        gidset.action = NULL;
}


/*
 * Reset the Filesystem set to default values
 */
static void reset_filesystemset(void) {
        filesystemset.resource = 0;
        filesystemset.operator = Operator_Equal;
        filesystemset.limit_absolute = -1;
        filesystemset.limit_percent = -1.;
        filesystemset.action = NULL;
}


/*
 * Reset the ICMP set to default values
 */
static void reset_icmpset(void) {
        memset(&icmpset, 0, sizeof(struct Icmp_T));
        icmpset.type = ICMP_ECHO;
        icmpset.size = ICMP_SIZE;
        icmpset.count = ICMP_ATTEMPT_COUNT;
        icmpset.timeout = Run.limits.networkTimeout;
}


/*
 * Reset the Rate set to default values
 */
static void reset_rateset(struct rate_t *r) {
        r->count = 1;
        r->cycles = 1;
}


/* ---------------------------------------------------------------- Checkers */


/*
 * Check service name for validity. The name is valid if it complies with
 * _validateName's rules and;
 * - Is unique
 * - Does not start with '/'
 */
static void check_name(char *name) {
        assert(name);
        const char *error = _validateName(name);
        if (error) {
                yyerror2("Service name %s", error);
                return;
        }
        if (Service_exists(name))
                yyerror2("Service name conflict, %s already defined", name);
        if (name && *name == '/')
                yyerror2("Service name '%s' must not start with '/'", name);
}


/*
 * Permission statement semantic check
 */
static int check_perm(int perm) {
        int result;
        char *status;
        char buf[STRLEN];

        snprintf(buf, STRLEN, "%d", perm);

        result = (int)strtol(buf, &status, 8);

        if (*status != '\0' || result < 0 || result > 07777)
                yyerror2("Permission statements must have an octal value between 0 and 7777");

        return result;
}


/*
 * Check the dependency graph for errors
 * by doing a topological sort, thereby finding any cycles.
 * Assures that graph is a Directed Acyclic Graph (DAG).
 */
static void check_depend(void) {
        Service_T depends_on = NULL;
        Service_T* dlt = &depend_list; /* the current tail of it                                 */
        bool done;                /* no unvisited nodes left?                               */
        bool found_some;          /* last iteration found anything new ?                    */
        depend_list = NULL;            /* depend_list will be the topological sorted Service_List */

        for (Service_T s = Service_List; s; s = s->next)
                for (Dependant_T d = s->dependantlist; d; d = d->next)
                        if (! Service_exists(d->dependant))
                                yyerror2("Depending service '%s' is not defined in the control file", d->dependant);
        if (cfg_errflag)
                return;

        do {
                done = true;
                found_some = false;
                for (Service_T s = Service_List; s; s = s->next) {
                        Dependant_T d;
                        if (s->visited)
                                continue;
                        done = false; // still unvisited nodes
                        depends_on = NULL;
                        for (d = s->dependantlist; d; d = d->next) {
                                Service_T dp = Service_get(d->dependant);
                                if (! dp->visited) {
                                        depends_on = dp;
                                }
                        }

                        if (! depends_on) {
                                s->visited = true;
                                found_some = true;
                                *dlt = s;
                                dlt = &s->next_depend;
                        }
                }
        } while (found_some && ! done);

        if (! done) {
                assert(depends_on);
                yyerror2("Found a depend loop in the control file involving the service '%s'", depends_on->name);
                return;
        }

        assert(depend_list);
        Service_List = depend_list;

        for (Service_T s = depend_list; s; s = s->next_depend)
                s->next = s->next_depend;
}


// Check and warn if the executable does not exist
static void check_exec(char *exec) {
        if (! File_exist(exec))
                yywarning2("Program does not exist: '%s'", exec);
        else if (! File_isExecutable(exec))
                yywarning2("Program is not executable: '%s'", exec);
}


/* Return a valid max forward value for SIP header */
static int verifyMaxForward(int mf) {
        if (mf == 0) {
                return INT_MAX; // Differentiate uninitialized (0) and explicit zero
        } else if (mf > 0 && mf <= 255) {
                return mf;
        }
        yywarning2("SIP max forward is outside the range [0..255]. Setting max forward to 70");
        return 70;
}


/* -------------------------------------------------------------------- Misc */


/*
 * Cleans up a hash string, tolower and remove byte separators
 */
static int cleanup_hash_string(char *hashstring) {
        int i = 0, j = 0;

        assert(hashstring);

        while (hashstring[i]) {
                if (isxdigit((int)hashstring[i])) {
                        hashstring[j] = tolower((int)hashstring[i]);
                        j++;
                }
                i++;
        }
        hashstring[j] = 0;
        return j;
}


/* Return deep copy of the command */
static command_t copycommand(command_t source) {
        int i;
        command_t copy = NULL;

        NEW(copy);
        copy->length = source->length;
        copy->has_uid = source->has_uid;
        copy->uid = source->uid;
        copy->has_gid = source->has_gid;
        copy->gid = source->gid;
        copy->timeout = source->timeout;
        for (i = 0; i < copy->length; i++)
                copy->arg[i] = Str_dup(source->arg[i]);
        copy->arg[copy->length] = NULL;

        return copy;
}


static void _setPEM(char **store, char *path, const char *description, bool isFile) {
        if (*store) {
                yyerror2("Duplicate %s '%s'", description, path);
                FREE(path);
        } else if (! File_exist(path)) {
                yyerror2("%s '%s' doesn't exist", description, path);
                FREE(path);
        } else if (! (isFile ? File_isFile(path) : File_isDirectory(path))) {
                yyerror2("%s '%s' is not a %s", description, path, isFile ? "file" : "directory");
                FREE(path);
        } else if (! File_isReadable(path)) {
                yyerror2("Cannot read %s '%s'", description, path);
                FREE(path);
        } else {
                sslset.flags = SSL_Enabled;
                *store = path;
        }
}


static void _setSSLOptions(SslOptions_T options) {
        options->allowSelfSigned = sslset.allowSelfSigned;
        FREE(options->CACertificateFile);
        options->CACertificateFile = sslset.CACertificateFile;
        FREE(options->CACertificatePath);
        options->CACertificatePath = sslset.CACertificatePath;
        FREE(options->checksum);
        options->checksum = sslset.checksum;
        options->checksumType = sslset.checksumType;
        FREE(options->ciphers);
        options->ciphers = sslset.ciphers;
        FREE(options->clientpemfile);
        options->clientpemfile = sslset.clientpemfile;
        options->flags = sslset.flags;
        FREE(options->pemfile);
        options->pemfile = sslset.pemfile;
        FREE(options->pemchain);
        options->pemchain = sslset.pemchain;
        FREE(options->pemkey);
        options->pemkey = sslset.pemkey;
        options->verify = sslset.verify;
        options->version = sslset.version;
        reset_sslset();
}


#ifdef HAVE_OPENSSL
static void _setSSLVersion(short version) {
        sslset.flags = SSL_Enabled;
        if (sslset.version == -1)
                sslset.version = version;
        else
                sslset.version |= version;
}
#endif


static void _unsetSSLVersion(short version) {
        if (sslset.version != -1)
                sslset.version &= ~version;
}


static void addsecurityattribute(char *value, StringOperator_Type operator, Action_Type failed, Action_Type succeeded) {
        SecurityAttribute_T attr;
        NEW(attr);

        if (operator == StringOperator_RegexMatch || operator == StringOperator_RegexNoMatch) {
                NEW(attr->regex_comp);

                int reg_return = regcomp(attr->regex_comp, value, REG_NOSUB|REG_EXTENDED);
                if (reg_return != 0) {
                        char errbuf[STRLEN];
                        regerror(reg_return, attr->regex_comp, errbuf, STRLEN);
                        yyerror2("Regex parsing error of '%s': %s", value, errbuf);
                        FREE(value);
                        FREE(attr->regex_comp);
                        FREE(attr);
                        return;
                }
        }

        addeventaction(&(attr->action), failed, succeeded);
        attr->operator = operator;
        attr->attribute = value;
        attr->next = current->secattrlist;
        current->secattrlist = attr;
}


static void addfiledescriptors(Operator_Type operator, bool total, long long value_absolute, float value_percent, Action_Type failed, Action_Type succeeded) {
        Filedescriptors_T fds;
        NEW(fds);
        addeventaction(&(fds->action), failed, succeeded);
        fds->total = total;
        fds->limit_absolute = value_absolute;
        fds->limit_percent = value_percent;
        fds->operator = operator;
        fds->next = current->filedescriptorslist;
        current->filedescriptorslist = fds;
}

static void _sanityCheckProtocol(void) {
        if (protocolset || portset.protocol->check == check_generic) {
                if (protocolset)
                        yyerror2("The test has more than one 'protocol' -- write each protocol in a test of its own");
                else
                        yyerror2("The PROTOCOL statement is not allowed after SEND or EXPECT");
                memset(&portset.parameters, 0, sizeof(portset.parameters));
        }
        protocolset = true;
}


static Hash_Type _checksumType(char *checksum, Hash_Type expected) {
        int length = cleanup_hash_string(checksum);
        switch (expected) {
                case Hash_Md5:
                        if (length != 32)
                                yyerror2("Unknown checksum type: [%s] is not MD5", checksum);
                        break;
                case Hash_Sha1:
                        if (length != 40)
                                yyerror2("Unknown checksum type: [%s] is not SHA1", checksum);
                        break;
                case Hash_Sha256:
                        if (length != 64)
                                yyerror2("Unknown checksum type: [%s] is not SHA256", checksum);
                        break;
                default:
                        if (length == 32)
                                return Hash_Md5;
                        if (length == 40)
                                return Hash_Sha1;
                        if (length == 64)
                                return Hash_Sha256;
                        yyerror2("Unknown checksum type: [%s] is not MD5, SHA1, nor SHA256", checksum);
                        break;
        }
        return expected;
}


static void _setCertificateChecksum(char *checksum, Hash_Type expected) {
        if (sslset.checksum) {
                yyerror2("The statement has more than one 'certificate checksum'");
                FREE(checksum);
        } else {
                sslset.checksum = checksum;
                sslset.checksumType = _checksumType(checksum, expected);
        }
}


static void _setRsaKeyChecksum(char *checksum, Hash_Type expected) {
        if (portset.parameters.mysql.rsaChecksum) {
                yyerror2("The test has more than one 'rsakey checksum'");
                FREE(checksum);
        } else {
                portset.parameters.mysql.rsaChecksum = checksum;
                portset.parameters.mysql.rsaChecksumType = _checksumType(checksum, expected);
        }
}


static void _sanityCheckEveryStatement(Service_T s) {
        if (s->every.type != Every_Initializing) {
                yyerror2("The service has more than one 'every' statement");
                switch (s->every.type) {
                        case Every_Cron:
                        case Every_NotInCron:
                                FREE(s->every.spec.cron);
                                break;
                        default:
                                break;
                }
        }
}

// Turn back on unreachable code warnings
#if defined(__clang__) || defined(__GNUC__)
#pragma GCC diagnostic pop
#endif
