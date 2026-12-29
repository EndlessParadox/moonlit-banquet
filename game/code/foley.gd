extends Node
## Short, non-musical interaction sounds. Render a few local PCM samples once, then pool voices.
const RATE=24000
const TYPES={
	"tap":[.074,713.,.18,.41,32.],
	"coin":[.266,1841.,.045,.64,18.],
	"lock":[.126,278.,.6,.6,21.],
	"slide":[.17,429.,.71,.4,12.],
	"place":[.128,177.,.27,.58,19.],
	"merge":[.55,960.,.066,.54,6.6],
	"xp":[.192,584.,.15,.42,15.],
	"begin":[.56,141.,.48,.66,6.8],
	"cast":[.36,681.,.42,.25,8.3],
	"hit":[.112,183.,.61,.37,31.],
	"heal":[.296,1283.,.109,.155,11.],
	"fall":[.21,178.,.48,.36,16.],
	"win":[.76,723.,.069,.55,5.3],
	"lose":[.85,115.,.26,.56,4.4],
	"warn":[.141,133.,.09,.46,19.]
}
var voices=[]
var samples={}
var rng=RandomNumberGenerator.new()
var volume=65
var gates={}
var voice_index=0

func prepare(level):
	volume=level
	rng.seed=812314
	for name_id in TYPES:
		samples[name_id]=synthesize(name_id,TYPES[name_id])
	for i in 12:
		var v=AudioStreamPlayer.new()
		add_child(v)
		voices.append(v)

func synthesize(key,spec):
	var frames=roundi(RATE*spec[0])
	var data=PackedByteArray()
	data.resize(2*frames)
	var phase=0.
	var phase2=0.
	var smooth=0.
	for i in frames:
		var t=i/float(RATE)
		var u=t/spec[0]
		var white_noise=rng.randf_range(-1.,1.)
		smooth=lerpf(smooth,white_noise,.09)
		var ratio=1.-.16*u
		var envelope=exp(-t*spec[4])*(1.-smoothstep(.82,1.,u))*minf(1.,i/52.)
		var noise=white_noise-smooth
		match key:
			"merge","win","heal":
				ratio=.94+.34*(1.-exp(-9.*t))
				noise=smooth
			"slide","cast","begin":
				envelope*=smoothstep(0.,.235,u)*2.8
				noise=smooth*2.41
				ratio=.53+.52*u
			"place","hit","lock","fall","lose","warn":
				ratio=1.68-.99*minf(u*2.5,1.)
				noise=smooth*2.4+.2*white_noise
			"coin":
				ratio=.998
		phase+=TAU*spec[1]*ratio/RATE
		phase2+=TAU*spec[1]*2.687*ratio/RATE
		var tone=sin(phase)*.68+sin(phase2)*.32
		var sample=lerpf(tone,noise,spec[2])*spec[3]*envelope
		data.encode_s16(2*i,clampi(roundi(sample*31700.),-32767,32767))
	var stream=AudioStreamWAV.new()
	stream.mix_rate=RATE
	stream.format=AudioStreamWAV.FORMAT_16_BITS
	stream.stereo=false
	stream.data=data
	return stream

func release_players():
	volume=0
	for voice in voices:
		voice.stop()
		voice.stream=null
	samples.clear()

func play(key,level=1.):
	if volume<=0 or not samples.has(key):
		return
	var now=Time.get_ticks_msec()
	var throttle=115 if key in ["hit","cast","heal","fall"] else 25
	if gates.has(key) and now-gates[key]<throttle:
		return
	gates[key]=now
	var v=voices[voice_index]
	voice_index=(voice_index+1)%voices.size()
	v.stop()
	v.stream=samples[key]
	v.pitch_scale=rng.randf_range(.958,1.046)
	v.volume_db=linear_to_db(clampf(level*volume*.0072,.001,1.))
	v.play()
