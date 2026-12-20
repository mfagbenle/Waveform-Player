#!/bin/sh

#-----------------------------------------------------------------------
# Configure HTG-ZRF8-R2 Reference Clocks
# v2 retains only the functions that are needed 

# use the following command in linux to replace the windows carriaige return with linux
# sed -i -e 's/\r$//' script_name.sh



# Variables
vInteractive=0
vPauseOnError=1
vInteractive=0
vRetVal=0
vTotalChecks=0

vScriptName=Vid_LMK_LMX_programmer # Test script name
vSCI18IS602Bus=0 # the main bus number same as $nxpPCA9548Bus
vSCI18IS602Found=1
vSCI18IS602Addr=0x2e
vLMKAddr=0x1 # the LMK chip select is connected to the SS0


# LMX related stuff
vLMXAddr=0x1
vLMX_SCI18IS602Found=1
vLMX_SCI18IS602Addr=0x2a
vLMX_SCI18IS602Bus=0

nxpPCA9548Bus=0 # the main bus number same as $vSCI18IS602Bus
nxpPCA9548BAddr=0x71


# Start banner
fStartBanner () {
   echo ""
   printf "#-----------------------------------------------------------------------\n"
   if [ $vInteractive -eq 1 ]; then
      printf "# $vScriptName: Hit ENTER to start...\n"
      read
   else
      printf "# $vScriptName: STARTED\n"
   fi
   printf "#-----------------------------------------------------------------------\n"
}


fErrorMon () {
   vTotalChecks=$(( $vTotalChecks + 1 ))
   if [ $1 -gt 0 ]; then
      vRetVal=$(( $vRetVal + 1 ))

      # Pause to review error
      if [ $vPauseOnError -eq 1 ]; then
         echo "Error detected ($vRetVal Errors, $vTotalChecks Checks)!  Hit ENTER to resume..."
         read vDummy
      else
         echo "Error detected ($vRetVal Errors, $vTotalChecks Checks)!"
      fi
   fi
}

# Configure LMK04208
fCfgLMK () {
	# Reference: https://manpages.debian.org/unstable/i2c-tools/i2cset.8.en.html

        # Configuring the i2cmux to channel 0 to talk to LMK via SCI18IS602
        i2cset -y $nxpPCA9548Bus $nxpPCA9548BAddr 0x01

	#fFindSCI18IS602

	if [ $vSCI18IS602Found -eq 1 ]; then
		# Configuring the SCI18IS602's functional mode # refer to data sheet 0xf0 is the interface function ID
                # 0x02 defines the SPI frequency and stuff
		i2cset -y $nxpPCA9548Bus $vSCI18IS602Addr 0xf0 0x02; fErrorMon $?
		#i2cget -y $vSCI18IS602Bus $vSCI18IS602Addr 0xf0; fErrorMon $?

        # Load LMK registers (source LMK04208_ckin0=12M8_ck0_7m68_ck1_7m68_ck2_122m88_ck4_122m88.txt)


        # R0 (INIT)       0x000090
        # R0      0x000010
        # R2      0x000200
        # R3      0x000306
        # R4      0x0004D1
        # R5      0x000563
        # R6      0x000650
        # R12     0x000C51
        # R13     0x000D04
        # R256    0x010018
        # R257    0x01010A
        # R258    0x010200
        # R259    0x010340
        # R260    0x010430
        # R261    0x010500
        # R262    0x010601
        # R263    0x010704
        # R264    0x010818
        # R265    0x01090A
        # R266    0x010A00
        # R267    0x010B40
        # R268    0x010C30
        # R269    0x010D00
        # R270    0x010E01
        # R271    0x010F04
        # R272    0x011018
        # R273    0x01110A
        # R274    0x011240
        # R275    0x011340
        # R276    0x011430
        # R277    0x011500
        # R278    0x011601
        # R279    0x011704
        # R280    0x011818
        # R281    0x01190A
        # R282    0x011A00
        # R283    0x011B40
        # R284    0x011C30
        # R285    0x011D00
        # R286    0x011E01
        # R287    0x011F04
        # R288    0x012018
        # R289    0x01210A
        # R290    0x012200
        # R291    0x012340
        # R292    0x012410
        # R293    0x012500
        # R294    0x012601
        # R295    0x012700
        # R296    0x012808
        # R297    0x01290A
        # R298    0x012A80
        # R299    0x012B40
        # R300    0x012C10
        # R301    0x012D00
        # R302    0x012E01
        # R303    0x012F00
        # R304    0x013002
        # R305    0x01310A
        # R306    0x013280
        # R307    0x013340
        # R308    0x013410
        # R309    0x013500
        # R310    0x013601
        # R311    0x013733
        # R312    0x013825
        # R313    0x013900
        # R314    0x013A0C
        # R315    0x013B00
        # R316    0x013C00
        # R317    0x013D08
        # R318    0x013E03
        # R319    0x013F00
        # R320    0x01400F
        # R321    0x014100
        # R322    0x014200
        # R323    0x014311
        # R324    0x014400
        # R325    0x014500
        # R326    0x014618
        # R327    0x01471A
        # R328    0x014802
        # R329    0x014942
        # R330    0x014A03
        # R331    0x014B06
        # R332    0x014C00
        # R333    0x014D00
        # R334    0x014EC0
        # R335    0x014F7F
        # R336    0x015001
        # R337    0x015102
        # R338    0x015200
        # R339    0x015300
        # R340    0x015478
        # R341    0x015500
        # R342    0x015678
        # R343    0x015700
        # R344    0x015896
        # R345    0x015900
        # R346    0x015A78
        # R347    0x015BD4
        # R348    0x015C20
        # R349    0x015D00
        # R350    0x015E1E
        # R351    0x015F0B
        # R352    0x016000
        # R353    0x016101
        # R354    0x01624C
        # R355    0x016300
        # R356    0x016400
        # R357    0x01650C
        # R361    0x016958
        # R362    0x016A20
        # R363    0x016B00
        # R364    0x016C00
        # R365    0x016D00
        # R366    0x016E13
        # R371    0x017310
        # R375    0x017700
        # R386    0x018200
        # R387    0x018300
        # R358    0x016600
        # R359    0x016700
        # R360    0x01680C
        # R1365   0x055500

        printf "Configuring LMK04208 output for clk0= MHz, clk1= MHz, clk2=122.88 MHz, clk4=122.88 MHz...\n"  #122.88
        i2cset -y $vSCI18IS602Bus $vSCI18IS602Addr $vLMKAddr 0x00 0x00 0x90 i; fErrorMon $?
        i2cset -y $vSCI18IS602Bus $vSCI18IS602Addr $vLMKAddr 0x00 0x00 0x10 i; fErrorMon $?
        i2cset -y $vSCI18IS602Bus $vSCI18IS602Addr $vLMKAddr 0x00 0x02 0x00 i; fErrorMon $?
        i2cset -y $vSCI18IS602Bus $vSCI18IS602Addr $vLMKAddr 0x00 0x03 0x06 i; fErrorMon $?
        i2cset -y $vSCI18IS602Bus $vSCI18IS602Addr $vLMKAddr 0x00 0x04 0xD1 i; fErrorMon $?
        i2cset -y $vSCI18IS602Bus $vSCI18IS602Addr $vLMKAddr 0x00 0x05 0x63 i; fErrorMon $?
        i2cset -y $vSCI18IS602Bus $vSCI18IS602Addr $vLMKAddr 0x00 0x06 0x50 i; fErrorMon $?
        i2cset -y $vSCI18IS602Bus $vSCI18IS602Addr $vLMKAddr 0x00 0x0C 0x51 i; fErrorMon $?
        i2cset -y $vSCI18IS602Bus $vSCI18IS602Addr $vLMKAddr 0x00 0x0D 0x04 i; fErrorMon $?
        i2cset -y $vSCI18IS602Bus $vSCI18IS602Addr $vLMKAddr 0x01 0x00 0x18 i; fErrorMon $?
        i2cset -y $vSCI18IS602Bus $vSCI18IS602Addr $vLMKAddr 0x01 0x01 0x0A i; fErrorMon $?
        i2cset -y $vSCI18IS602Bus $vSCI18IS602Addr $vLMKAddr 0x01 0x02 0x00 i; fErrorMon $?
        i2cset -y $vSCI18IS602Bus $vSCI18IS602Addr $vLMKAddr 0x01 0x03 0x40 i; fErrorMon $?
        i2cset -y $vSCI18IS602Bus $vSCI18IS602Addr $vLMKAddr 0x01 0x04 0x30 i; fErrorMon $?
        i2cset -y $vSCI18IS602Bus $vSCI18IS602Addr $vLMKAddr 0x01 0x05 0x00 i; fErrorMon $?
        i2cset -y $vSCI18IS602Bus $vSCI18IS602Addr $vLMKAddr 0x01 0x06 0x01 i; fErrorMon $?
        i2cset -y $vSCI18IS602Bus $vSCI18IS602Addr $vLMKAddr 0x01 0x07 0x04 i; fErrorMon $?
        i2cset -y $vSCI18IS602Bus $vSCI18IS602Addr $vLMKAddr 0x01 0x08 0x18 i; fErrorMon $?
        i2cset -y $vSCI18IS602Bus $vSCI18IS602Addr $vLMKAddr 0x01 0x09 0x0A i; fErrorMon $?
        i2cset -y $vSCI18IS602Bus $vSCI18IS602Addr $vLMKAddr 0x01 0x0A 0x00 i; fErrorMon $?
        i2cset -y $vSCI18IS602Bus $vSCI18IS602Addr $vLMKAddr 0x01 0x0B 0x40 i; fErrorMon $?
        i2cset -y $vSCI18IS602Bus $vSCI18IS602Addr $vLMKAddr 0x01 0x0C 0x30 i; fErrorMon $?
        i2cset -y $vSCI18IS602Bus $vSCI18IS602Addr $vLMKAddr 0x01 0x0D 0x00 i; fErrorMon $?
        i2cset -y $vSCI18IS602Bus $vSCI18IS602Addr $vLMKAddr 0x01 0x0E 0x01 i; fErrorMon $?
        i2cset -y $vSCI18IS602Bus $vSCI18IS602Addr $vLMKAddr 0x01 0x0F 0x04 i; fErrorMon $?
        i2cset -y $vSCI18IS602Bus $vSCI18IS602Addr $vLMKAddr 0x01 0x10 0x18 i; fErrorMon $?
        i2cset -y $vSCI18IS602Bus $vSCI18IS602Addr $vLMKAddr 0x01 0x11 0x0A i; fErrorMon $?
        i2cset -y $vSCI18IS602Bus $vSCI18IS602Addr $vLMKAddr 0x01 0x12 0x40 i; fErrorMon $?
        i2cset -y $vSCI18IS602Bus $vSCI18IS602Addr $vLMKAddr 0x01 0x13 0x40 i; fErrorMon $?
        i2cset -y $vSCI18IS602Bus $vSCI18IS602Addr $vLMKAddr 0x01 0x14 0x30 i; fErrorMon $?
        i2cset -y $vSCI18IS602Bus $vSCI18IS602Addr $vLMKAddr 0x01 0x15 0x00 i; fErrorMon $?
        i2cset -y $vSCI18IS602Bus $vSCI18IS602Addr $vLMKAddr 0x01 0x16 0x01 i; fErrorMon $?
        i2cset -y $vSCI18IS602Bus $vSCI18IS602Addr $vLMKAddr 0x01 0x17 0x04 i; fErrorMon $?
        i2cset -y $vSCI18IS602Bus $vSCI18IS602Addr $vLMKAddr 0x01 0x18 0x18 i; fErrorMon $?
        i2cset -y $vSCI18IS602Bus $vSCI18IS602Addr $vLMKAddr 0x01 0x19 0x0A i; fErrorMon $?
        i2cset -y $vSCI18IS602Bus $vSCI18IS602Addr $vLMKAddr 0x01 0x1A 0x00 i; fErrorMon $?
        i2cset -y $vSCI18IS602Bus $vSCI18IS602Addr $vLMKAddr 0x01 0x1B 0x40 i; fErrorMon $?
        i2cset -y $vSCI18IS602Bus $vSCI18IS602Addr $vLMKAddr 0x01 0x1C 0x30 i; fErrorMon $?
        i2cset -y $vSCI18IS602Bus $vSCI18IS602Addr $vLMKAddr 0x01 0x1D 0x00 i; fErrorMon $?
        i2cset -y $vSCI18IS602Bus $vSCI18IS602Addr $vLMKAddr 0x01 0x1E 0x01 i; fErrorMon $?
        i2cset -y $vSCI18IS602Bus $vSCI18IS602Addr $vLMKAddr 0x01 0x1F 0x04 i; fErrorMon $?
        i2cset -y $vSCI18IS602Bus $vSCI18IS602Addr $vLMKAddr 0x01 0x20 0x18 i; fErrorMon $?
        i2cset -y $vSCI18IS602Bus $vSCI18IS602Addr $vLMKAddr 0x01 0x21 0x0A i; fErrorMon $?
        i2cset -y $vSCI18IS602Bus $vSCI18IS602Addr $vLMKAddr 0x01 0x22 0x00 i; fErrorMon $?
        i2cset -y $vSCI18IS602Bus $vSCI18IS602Addr $vLMKAddr 0x01 0x23 0x40 i; fErrorMon $?
        i2cset -y $vSCI18IS602Bus $vSCI18IS602Addr $vLMKAddr 0x01 0x24 0x10 i; fErrorMon $?
        i2cset -y $vSCI18IS602Bus $vSCI18IS602Addr $vLMKAddr 0x01 0x25 0x00 i; fErrorMon $?
        i2cset -y $vSCI18IS602Bus $vSCI18IS602Addr $vLMKAddr 0x01 0x26 0x01 i; fErrorMon $?
        i2cset -y $vSCI18IS602Bus $vSCI18IS602Addr $vLMKAddr 0x01 0x27 0x00 i; fErrorMon $?
        i2cset -y $vSCI18IS602Bus $vSCI18IS602Addr $vLMKAddr 0x01 0x28 0x08 i; fErrorMon $?
        i2cset -y $vSCI18IS602Bus $vSCI18IS602Addr $vLMKAddr 0x01 0x29 0x0A i; fErrorMon $?
        i2cset -y $vSCI18IS602Bus $vSCI18IS602Addr $vLMKAddr 0x01 0x2A 0x80 i; fErrorMon $?
        i2cset -y $vSCI18IS602Bus $vSCI18IS602Addr $vLMKAddr 0x01 0x2B 0x40 i; fErrorMon $?
        i2cset -y $vSCI18IS602Bus $vSCI18IS602Addr $vLMKAddr 0x01 0x2C 0x10 i; fErrorMon $?
        i2cset -y $vSCI18IS602Bus $vSCI18IS602Addr $vLMKAddr 0x01 0x2D 0x00 i; fErrorMon $?
        i2cset -y $vSCI18IS602Bus $vSCI18IS602Addr $vLMKAddr 0x01 0x2E 0x01 i; fErrorMon $?
        i2cset -y $vSCI18IS602Bus $vSCI18IS602Addr $vLMKAddr 0x01 0x2F 0x00 i; fErrorMon $?
        i2cset -y $vSCI18IS602Bus $vSCI18IS602Addr $vLMKAddr 0x01 0x30 0x02 i; fErrorMon $?
        i2cset -y $vSCI18IS602Bus $vSCI18IS602Addr $vLMKAddr 0x01 0x31 0x0A i; fErrorMon $?
        i2cset -y $vSCI18IS602Bus $vSCI18IS602Addr $vLMKAddr 0x01 0x32 0x80 i; fErrorMon $?
        i2cset -y $vSCI18IS602Bus $vSCI18IS602Addr $vLMKAddr 0x01 0x33 0x40 i; fErrorMon $?
        i2cset -y $vSCI18IS602Bus $vSCI18IS602Addr $vLMKAddr 0x01 0x34 0x10 i; fErrorMon $?
        i2cset -y $vSCI18IS602Bus $vSCI18IS602Addr $vLMKAddr 0x01 0x35 0x00 i; fErrorMon $?
        i2cset -y $vSCI18IS602Bus $vSCI18IS602Addr $vLMKAddr 0x01 0x36 0x01 i; fErrorMon $?
        i2cset -y $vSCI18IS602Bus $vSCI18IS602Addr $vLMKAddr 0x01 0x37 0x33 i; fErrorMon $?
        i2cset -y $vSCI18IS602Bus $vSCI18IS602Addr $vLMKAddr 0x01 0x38 0x25 i; fErrorMon $?
        i2cset -y $vSCI18IS602Bus $vSCI18IS602Addr $vLMKAddr 0x01 0x39 0x00 i; fErrorMon $?
        i2cset -y $vSCI18IS602Bus $vSCI18IS602Addr $vLMKAddr 0x01 0x3A 0x0C i; fErrorMon $?
        i2cset -y $vSCI18IS602Bus $vSCI18IS602Addr $vLMKAddr 0x01 0x3B 0x00 i; fErrorMon $?
        i2cset -y $vSCI18IS602Bus $vSCI18IS602Addr $vLMKAddr 0x01 0x3C 0x00 i; fErrorMon $?
        i2cset -y $vSCI18IS602Bus $vSCI18IS602Addr $vLMKAddr 0x01 0x3D 0x08 i; fErrorMon $?
        i2cset -y $vSCI18IS602Bus $vSCI18IS602Addr $vLMKAddr 0x01 0x3E 0x03 i; fErrorMon $?
        i2cset -y $vSCI18IS602Bus $vSCI18IS602Addr $vLMKAddr 0x01 0x3F 0x00 i; fErrorMon $?
        i2cset -y $vSCI18IS602Bus $vSCI18IS602Addr $vLMKAddr 0x01 0x40 0x0F i; fErrorMon $?
        i2cset -y $vSCI18IS602Bus $vSCI18IS602Addr $vLMKAddr 0x01 0x41 0x00 i; fErrorMon $?
        i2cset -y $vSCI18IS602Bus $vSCI18IS602Addr $vLMKAddr 0x01 0x42 0x00 i; fErrorMon $?
        i2cset -y $vSCI18IS602Bus $vSCI18IS602Addr $vLMKAddr 0x01 0x43 0x11 i; fErrorMon $?
        i2cset -y $vSCI18IS602Bus $vSCI18IS602Addr $vLMKAddr 0x01 0x44 0x00 i; fErrorMon $?
        i2cset -y $vSCI18IS602Bus $vSCI18IS602Addr $vLMKAddr 0x01 0x45 0x00 i; fErrorMon $?
        i2cset -y $vSCI18IS602Bus $vSCI18IS602Addr $vLMKAddr 0x01 0x46 0x18 i; fErrorMon $?
        i2cset -y $vSCI18IS602Bus $vSCI18IS602Addr $vLMKAddr 0x01 0x47 0x1A i; fErrorMon $?
        i2cset -y $vSCI18IS602Bus $vSCI18IS602Addr $vLMKAddr 0x01 0x48 0x02 i; fErrorMon $?
        i2cset -y $vSCI18IS602Bus $vSCI18IS602Addr $vLMKAddr 0x01 0x49 0x42 i; fErrorMon $?
        i2cset -y $vSCI18IS602Bus $vSCI18IS602Addr $vLMKAddr 0x01 0x4A 0x03 i; fErrorMon $?
        i2cset -y $vSCI18IS602Bus $vSCI18IS602Addr $vLMKAddr 0x01 0x4B 0x06 i; fErrorMon $?
        i2cset -y $vSCI18IS602Bus $vSCI18IS602Addr $vLMKAddr 0x01 0x4C 0x00 i; fErrorMon $?
        i2cset -y $vSCI18IS602Bus $vSCI18IS602Addr $vLMKAddr 0x01 0x4D 0x00 i; fErrorMon $?
        i2cset -y $vSCI18IS602Bus $vSCI18IS602Addr $vLMKAddr 0x01 0x4E 0xC0 i; fErrorMon $?
        i2cset -y $vSCI18IS602Bus $vSCI18IS602Addr $vLMKAddr 0x01 0x4F 0x7F i; fErrorMon $?
        i2cset -y $vSCI18IS602Bus $vSCI18IS602Addr $vLMKAddr 0x01 0x50 0x01 i; fErrorMon $?
        i2cset -y $vSCI18IS602Bus $vSCI18IS602Addr $vLMKAddr 0x01 0x51 0x02 i; fErrorMon $?
        i2cset -y $vSCI18IS602Bus $vSCI18IS602Addr $vLMKAddr 0x01 0x52 0x00 i; fErrorMon $?
        i2cset -y $vSCI18IS602Bus $vSCI18IS602Addr $vLMKAddr 0x01 0x53 0x00 i; fErrorMon $?
        i2cset -y $vSCI18IS602Bus $vSCI18IS602Addr $vLMKAddr 0x01 0x54 0x78 i; fErrorMon $?
        i2cset -y $vSCI18IS602Bus $vSCI18IS602Addr $vLMKAddr 0x01 0x55 0x00 i; fErrorMon $?
        i2cset -y $vSCI18IS602Bus $vSCI18IS602Addr $vLMKAddr 0x01 0x56 0x78 i; fErrorMon $?
        i2cset -y $vSCI18IS602Bus $vSCI18IS602Addr $vLMKAddr 0x01 0x57 0x00 i; fErrorMon $?
        i2cset -y $vSCI18IS602Bus $vSCI18IS602Addr $vLMKAddr 0x01 0x58 0x96 i; fErrorMon $?
        i2cset -y $vSCI18IS602Bus $vSCI18IS602Addr $vLMKAddr 0x01 0x59 0x00 i; fErrorMon $?
        i2cset -y $vSCI18IS602Bus $vSCI18IS602Addr $vLMKAddr 0x01 0x5A 0x78 i; fErrorMon $?
        i2cset -y $vSCI18IS602Bus $vSCI18IS602Addr $vLMKAddr 0x01 0x5B 0xD4 i; fErrorMon $?
        i2cset -y $vSCI18IS602Bus $vSCI18IS602Addr $vLMKAddr 0x01 0x5C 0x20 i; fErrorMon $?
        i2cset -y $vSCI18IS602Bus $vSCI18IS602Addr $vLMKAddr 0x01 0x5D 0x00 i; fErrorMon $?
        i2cset -y $vSCI18IS602Bus $vSCI18IS602Addr $vLMKAddr 0x01 0x5E 0x1E i; fErrorMon $?
        i2cset -y $vSCI18IS602Bus $vSCI18IS602Addr $vLMKAddr 0x01 0x5F 0x0B i; fErrorMon $?
        i2cset -y $vSCI18IS602Bus $vSCI18IS602Addr $vLMKAddr 0x01 0x60 0x00 i; fErrorMon $?
        i2cset -y $vSCI18IS602Bus $vSCI18IS602Addr $vLMKAddr 0x01 0x61 0x01 i; fErrorMon $?
        i2cset -y $vSCI18IS602Bus $vSCI18IS602Addr $vLMKAddr 0x01 0x62 0x4C i; fErrorMon $?
        i2cset -y $vSCI18IS602Bus $vSCI18IS602Addr $vLMKAddr 0x01 0x63 0x00 i; fErrorMon $?
        i2cset -y $vSCI18IS602Bus $vSCI18IS602Addr $vLMKAddr 0x01 0x64 0x00 i; fErrorMon $?
        i2cset -y $vSCI18IS602Bus $vSCI18IS602Addr $vLMKAddr 0x01 0x65 0x0C i; fErrorMon $?
        i2cset -y $vSCI18IS602Bus $vSCI18IS602Addr $vLMKAddr 0x01 0x69 0x58 i; fErrorMon $?
        i2cset -y $vSCI18IS602Bus $vSCI18IS602Addr $vLMKAddr 0x01 0x6A 0x20 i; fErrorMon $?
        i2cset -y $vSCI18IS602Bus $vSCI18IS602Addr $vLMKAddr 0x01 0x6B 0x00 i; fErrorMon $?
        i2cset -y $vSCI18IS602Bus $vSCI18IS602Addr $vLMKAddr 0x01 0x6C 0x00 i; fErrorMon $?
        i2cset -y $vSCI18IS602Bus $vSCI18IS602Addr $vLMKAddr 0x01 0x6D 0x00 i; fErrorMon $?
        i2cset -y $vSCI18IS602Bus $vSCI18IS602Addr $vLMKAddr 0x01 0x6E 0x13 i; fErrorMon $?
        i2cset -y $vSCI18IS602Bus $vSCI18IS602Addr $vLMKAddr 0x01 0x73 0x10 i; fErrorMon $?
        i2cset -y $vSCI18IS602Bus $vSCI18IS602Addr $vLMKAddr 0x01 0x77 0x00 i; fErrorMon $?
        i2cset -y $vSCI18IS602Bus $vSCI18IS602Addr $vLMKAddr 0x01 0x82 0x00 i; fErrorMon $?
        i2cset -y $vSCI18IS602Bus $vSCI18IS602Addr $vLMKAddr 0x01 0x83 0x00 i; fErrorMon $?
        i2cset -y $vSCI18IS602Bus $vSCI18IS602Addr $vLMKAddr 0x01 0x66 0x00 i; fErrorMon $?
        i2cset -y $vSCI18IS602Bus $vSCI18IS602Addr $vLMKAddr 0x01 0x67 0x00 i; fErrorMon $?
        i2cset -y $vSCI18IS602Bus $vSCI18IS602Addr $vLMKAddr 0x01 0x68 0x0C i; fErrorMon $?
        i2cset -y $vSCI18IS602Bus $vSCI18IS602Addr $vLMKAddr 0x05 0x55 0x00 i; fErrorMon $?
            printf "Configuring LMK04208 done \n \n"
	fi
}




# Configure LMX2594 to 122.88 MHz ref
fCfgLMX2594_122_88 () {
        # Reference: https://manpages.debian.org/unstable/i2c-tools/i2cset.8.en.html


        if [ $vLMX_SCI18IS602Found -eq 1 ]; then
                printf "Configuring LMX2594_$vLMXAddr to 122.88 MHz ref\n"
                i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x00 0x25 0x9E i
                i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x00 0x25 0x9C i
                i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x70 0x00 0x00 i
                i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x6F 0x00 0x00 i
                i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x6E 0x00 0x00 i
                i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x6D 0x00 0x00 i
                i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x6C 0x00 0x00 i
                i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x6B 0x00 0x00 i
                i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x6A 0x00 0x00 i
                i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x69 0x00 0x21 i
                i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x68 0x00 0x00 i
                i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x67 0x00 0x00 i
                i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x66 0x00 0x00 i
                i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x65 0x00 0x11 i
                i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x64 0x00 0x00 i
                i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x63 0x00 0x00 i
                i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x62 0x00 0x00 i
                i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x61 0x08 0x88 i
                i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x60 0x00 0x00 i
                i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x5F 0x00 0x00 i
                i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x5E 0x00 0x00 i
                i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x5D 0x00 0x00 i
                i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x5C 0x00 0x00 i
                i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x5B 0x00 0x00 i
                i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x5A 0x00 0x00 i
                i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x59 0x00 0x00 i
                i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x58 0x00 0x00 i
                i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x57 0x00 0x00 i
                i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x56 0x00 0x00 i
                i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x55 0x00 0x00 i
                i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x54 0x00 0x00 i
                i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x53 0x00 0x00 i
                i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x52 0x00 0x00 i
                i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x51 0x00 0x00 i
                i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x50 0x00 0x00 i
                i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x4F 0x00 0x00 i
                i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x4E 0x00 0xE5 i
                i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x4D 0x00 0x00 i
                i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x4C 0x00 0x0C i
                i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x4B 0x0A 0x40 i
                i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x4A 0x00 0x00 i
                i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x49 0x00 0x3F i
                i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x48 0x00 0x01 i
                i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x47 0x00 0x81 i
                i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x46 0xC3 0x50 i
                i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x45 0x00 0x00 i
                i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x44 0x03 0xE8 i
                i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x43 0x00 0x00 i
                i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x42 0x01 0xF4 i
                i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x41 0x00 0x00 i
                i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x40 0x13 0x88 i
                i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x3F 0x00 0x00 i
                i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x3E 0x03 0x22 i
                i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x3D 0x00 0xA8 i
                i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x3C 0x00 0x00 i
                i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x3B 0x00 0x01 i
                i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x3A 0x00 0x01 i
                i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x39 0x00 0x20 i
                i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x38 0x00 0x00 i
                i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x37 0x00 0x00 i
                i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x36 0x00 0x00 i
                i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x35 0x00 0x00 i
                i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x34 0x08 0x20 i
                i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x33 0x00 0x80 i
                i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x32 0x00 0x00 i
                i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x31 0x41 0x80 i
                i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x30 0x03 0x00 i
                i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x2F 0x03 0x00 i
                i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x2E 0x07 0xFC i
                i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x2D 0xC0 0xD8 i
                i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x2C 0x18 0x21 i
                i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x2B 0x00 0x00 i
                i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x2A 0x00 0x00 i
                i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x29 0x00 0x00 i
                i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x28 0x00 0x00 i
                i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x27 0x03 0xE8 i
                i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x26 0x00 0x00 i
                i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x25 0x01 0x04 i
                i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x24 0x00 0x20 i
                i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x23 0x00 0x04 i
                i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x22 0x00 0x00 i
                i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x21 0x1E 0x21 i
                i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x20 0x03 0x93 i
                i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x1F 0x43 0xEC i
                i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x1E 0x31 0x8C i
                i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x1D 0x31 0x8C i
                i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x1C 0x04 0x88 i
                i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x1B 0x00 0x02 i
                i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x1A 0x0D 0xB0 i
                i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x19 0x06 0x24 i
                i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x18 0x07 0x1A i
                i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x17 0x00 0x7C i
                i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x16 0x00 0x01 i
                i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x15 0x04 0x01 i
                i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x14 0xC8 0x48 i
                i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x13 0x27 0xB7 i
                i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x12 0x00 0x64 i
                i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x11 0x01 0xF4 i
                i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x10 0x00 0x80 i
                i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x0F 0x06 0x4F i
                i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x0E 0x1E 0x70 i
                i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x0D 0x40 0x00 i
                i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x0C 0x50 0x01 i
                i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x0B 0x00 0x18 i
                i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x0A 0x10 0xD8 i
                i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x09 0x16 0x04 i
                i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x08 0x20 0x00 i
                i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x07 0x40 0xB2 i
                i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x06 0xC8 0x02 i
                i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x05 0x00 0xC8 i
                i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x04 0x0A 0x43 i
                i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x03 0x06 0x42 i
                i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x02 0x05 0x00 i
                i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x01 0x08 0x08 i
                i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x00 0x25 0x9C i
                printf "Configuring LMX2594_$vLMXAddr.... done\n \n"
                fi
}


# Configure LMX2594 to 245.76 MHz ref
fCfgLMX2594_245_76 () {
        # Reference: https://manpages.debian.org/unstable/i2c-tools/i2cset.8.en.html


        if [ $vLMX_SCI18IS602Found -eq 1 ]; then
                printf "Configuring LMX2594_$vLMXAddr to 245.76 MHz ref\n" 
i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x00 0x25 0x9E i
i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x00 0x25 0x9C i
i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x70 0x00 0x00 i
i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x6F 0x00 0x00 i
i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x6E 0x00 0x00 i
i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x6D 0x00 0x00 i
i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x6C 0x00 0x00 i
i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x6B 0x00 0x00 i
i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x6A 0x00 0x00 i
i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x69 0x00 0x21 i
i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x68 0x00 0x00 i
i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x67 0x00 0x00 i
i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x66 0x00 0x00 i
i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x65 0x00 0x11 i
i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x64 0x00 0x00 i
i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x63 0x00 0x00 i
i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x62 0x00 0x00 i
i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x61 0x08 0x88 i
i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x60 0x00 0x00 i
i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x5F 0x00 0x00 i
i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x5E 0x00 0x00 i
i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x5D 0x00 0x00 i
i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x5C 0x00 0x00 i
i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x5B 0x00 0x00 i
i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x5A 0x00 0x00 i
i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x59 0x00 0x00 i
i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x58 0x00 0x00 i
i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x57 0x00 0x00 i
i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x56 0x00 0x00 i
i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x55 0x00 0x00 i
i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x54 0x00 0x00 i
i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x53 0x00 0x00 i
i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x52 0x00 0x00 i
i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x51 0x00 0x00 i
i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x50 0x00 0x00 i
i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x4F 0x00 0x00 i
i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x4E 0x00 0xE5 i
i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x4D 0x00 0x00 i
i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x4C 0x00 0x0C i
i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x4B 0x09 0xC0 i
i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x4A 0x00 0x00 i
i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x49 0x00 0x3F i
i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x48 0x00 0x01 i
i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x47 0x00 0x81 i
i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x46 0xC3 0x50 i
i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x45 0x00 0x00 i
i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x44 0x03 0xE8 i
i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x43 0x00 0x00 i
i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x42 0x01 0xF4 i
i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x41 0x00 0x00 i
i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x40 0x13 0x88 i
i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x3F 0x00 0x00 i
i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x3E 0x03 0x22 i
i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x3D 0x00 0xA8 i
i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x3C 0x00 0x00 i
i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x3B 0x00 0x01 i
i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x3A 0x00 0x01 i
i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x39 0x00 0x20 i
i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x38 0x00 0x00 i
i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x37 0x00 0x00 i
i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x36 0x00 0x00 i
i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x35 0x00 0x00 i
i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x34 0x08 0x20 i
i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x33 0x00 0x80 i
i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x32 0x00 0x00 i
i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x31 0x41 0x80 i
i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x30 0x03 0x00 i
i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x2F 0x03 0x00 i
i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x2E 0x07 0xFC i
i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x2D 0xC0 0xD8 i
i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x2C 0x18 0x21 i
i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x2B 0x00 0x00 i
i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x2A 0x00 0x00 i
i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x29 0x00 0x00 i
i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x28 0x00 0x00 i
i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x27 0x03 0xE8 i
i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x26 0x00 0x00 i
i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x25 0x01 0x04 i
i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x24 0x00 0x20 i
i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x23 0x00 0x04 i
i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x22 0x00 0x00 i
i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x21 0x1E 0x21 i
i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x20 0x03 0x93 i
i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x1F 0x43 0xEC i
i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x1E 0x31 0x8C i
i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x1D 0x31 0x8C i
i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x1C 0x04 0x88 i
i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x1B 0x00 0x02 i
i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x1A 0x0D 0xB0 i
i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x19 0x06 0x24 i
i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x18 0x07 0x1A i
i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x17 0x00 0x7C i
i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x16 0x00 0x01 i
i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x15 0x04 0x01 i
i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x14 0xC8 0x48 i
i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x13 0x27 0xB7 i
i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x12 0x00 0x64 i
i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x11 0x01 0xF4 i
i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x10 0x00 0x80 i
i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x0F 0x06 0x4F i
i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x0E 0x1E 0x70 i
i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x0D 0x40 0x00 i
i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x0C 0x50 0x01 i
i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x0B 0x00 0x18 i
i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x0A 0x10 0xD8 i
i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x09 0x16 0x04 i
i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x08 0x20 0x00 i
i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x07 0x40 0xB2 i
i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x06 0xC8 0x02 i
i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x05 0x00 0xC8 i
i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x04 0x0A 0x43 i
i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x03 0x06 0x42 i
i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x02 0x05 0x00 i
i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x01 0x08 0x08 i
i2cset -y $vLMX_SCI18IS602Bus $vLMX_SCI18IS602Addr $vLMXAddr 0x00 0x25 0x9C i

				fi
}




fStartBanner
fCfgLMK
########################################
## configure the LMX chip that connects to the PLLs
# Configuring the i2cmux to channel 0 to talk to LMX via its SCI18IS602
i2cset -y $nxpPCA9548Bus $nxpPCA9548BAddr 0x08 # the LMX are connected through 3rd channel 
# Configuring the SCI18IS602's functional mode # refer to data sheet 0xf0 is the interface function ID
# 0x02 defines the SPI frequency and stuff
i2cset -y $nxpPCA9548Bus $vLMX_SCI18IS602Addr 0xf0 0x02; fErrorMon $?
#define the LMX chip that is needed to be programmed (to enable the chip select)
vLMXAddr=0x1
#fCfgLMX2594_122_88
fCfgLMX2594_245_76
vLMXAddr=0x2
fCfgLMX2594_245_76
vLMXAddr=0x4
fCfgLMX2594_245_76
