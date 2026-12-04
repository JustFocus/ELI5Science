# Idempotent: safe to run on every deploy. Records are matched on natural keys
# (username, article title, annotation offsets, ...) and linked through
# associations, never hardcoded ids. Content ported from the 2016 seed data.
#
# The guest password is intentionally public (demo account behind the
# "Log In as Guest" button). The persona accounts only own seed content, so
# they get random passwords: their legacy passwords are public in git history.

users = [
  { username: User::GUEST_USERNAME, password: "guestguest", expertise: "Jet Propulsion" },
  { username: "EngineerGuy", password: SecureRandom.base58(24), expertise: "Electrical Engineering" },
  { username: "CSPro", password: SecureRandom.base58(24), expertise: "Computer Science" },
  { username: "TheRocketeer", password: SecureRandom.base58(24), expertise: "Rocket Science" },
  { username: "AstroAmara", password: SecureRandom.base58(24), expertise: "Astrophysics" },
  { username: "QuarkQuinn", password: SecureRandom.base58(24), expertise: "Particle Physics" },
  { username: "NeuroNadia", password: SecureRandom.base58(24), expertise: "Neuroscience" },
  { username: "GeoGabe", password: SecureRandom.base58(24), expertise: "Geology" },
  { username: "ClimateCal", password: SecureRandom.base58(24), expertise: "Climate Science" },
  { username: "MarineMaya", password: SecureRandom.base58(24), expertise: "Marine Biology" },
  { username: "BioChemBea", password: SecureRandom.base58(24), expertise: "Biochemistry" }
].to_h do |attrs|
  user = User.find_or_create_by!(username: attrs[:username]) do |u|
    u.password = attrs[:password]
    u.expertise = attrs[:expertise]
  end
  [ user.username, user ]
end

# Seeded activity trails what it responds to by some hours, never landing in
# the future (the 2016 content is created at seed time).
seeded_at = ->(after, hours) { [ after + hours.hours, Time.current ].min }

# [ selection_start, selection_length ] in UTF-16 code units of a phrase that
# occurs exactly once in body.
utf16_range = lambda do |body, phrase|
  index = body.index(phrase)
  raise ArgumentError, "#{phrase.inspect} must occur exactly once" if index.nil? || body.rindex(phrase) != index
  utf16_length = ->(text) { text.encode("UTF-16LE").bytesize / 2 }
  [ utf16_length.(body[0, index]), utf16_length.(phrase) ]
end

# Likes then dislikes from persona accounts other than the author. offset
# rotates who votes so it is not always the same accounts.
personas = users.except(User::GUEST_USERNAME).values
cast_votes = lambda do |record, likes, dislikes, offset|
  voters = personas.reject { |user| user == record.user }.rotate(offset)
  raise ArgumentError, "not enough personas to vote on #{record.inspect}" if likes + dislikes > voters.size
  voters.first(likes + dislikes).each_with_index do |voter, index|
    record.votes.find_or_create_by!(user: voter) { |vote| vote.choice = index < likes ? :like : :dislike }
  end
end

articles = [
  {
    title: "Rocket Engines",
    user: "guest_user",
    image_link: "/seed-images/rocket-engines.jpg",
    body: "A rocket engine is a type of jet engine that uses only stored rocket propellant mass for forming its high speed propulsive jet. Rocket engines are reaction engines, obtaining thrust in accordance with Newton's third law. Most rocket engines are internal combustion engines, although non-combusting forms (such as cold gas thrusters) also exist. Vehicles propelled by rocket engines are commonly called rockets. Since they need no external material to form their jet, rocket engines can perform in a vacuum and thus can be used to propel spacecraft and ballistic missiles. Compared to other types of jet engines, rocket engines have the highest thrust, are by far the lightest, but are the least propellant efficient (have the lowest specific impulse). The ideal exhaust is hydrogen, the lightest of all gases, but chemical rockets produce a mix of heavier species, reducing the exhaust velocity. Rocket engines become more efficient at high velocities (due to greater propulsive efficiency and Oberth effect). Since they do not require an atmosphere, they are well suited for uses at very high altitude and in space."
  },
  {
    title: "Specific Impulse",
    user: "guest_user",
    image_link: "/seed-images/specific-impulse.jpg",
    body: "Specific impulse (usually abbreviated Isp) is a measure of the efficiency of rocket and jet engines. By definition, it is the total impulse (or change in momentum) delivered per unit of propellant consumed, and is dimensionally equivalent to the thrust generated divided by the propellant flow rate. If mass (kilogram or slug) is used as the unit of propellant, then specific impulse has units of velocity. If weight (newton or pound) is used instead, then specific impulse has units of time (seconds). Multiplying by the gravitational constant (g0) converts it from the weight basis to the mass basis. A propulsion method and system with a higher specific impulse uses the mass or weight of the propellant more efficiently in creating forward thrust, and in the case of a rocket, the less propellant needed for a given delta-v, per the Tsiolkovsky rocket equation. In rockets, this does necessarily mean the engine is more efficient at gaining altitude, distance, or velocity. This is because if an engine burns the propellant faster, the rocket has less weight for a longer period of time, which makes better use of the total force times time that was acquired from the propellant. This is much less of a consideration in jet engines that employ wings and outside air for combustion to carry payloads that are much heavier than the propellant. Specific impulse includes the contribution to impulse provided by external air that has been used for combustion and is exhausted with the spent propellant. Jet engines using outside air therefore have a much higher specific impulse than rocket engines. The specific impulse in terms of propellant mass spent (multiplying the weight-based Isp in seconds by g0) is in units of distance per time which is an artificial velocity called the 'effective exhaust velocity'. This is higher than the actual exhaust velocity because the mass of the combustion air is not being accounted for. Actual and effective exhaust velocity are the same in rocket engines not utilizing air. Specific impulse is inversely proportional to specific fuel consumption by the relationship Isp=1/(go*SFC) for SFC in kg/N-s and Isp = 3600/SFC for SFC in lb/lbf-hr."
  },
  {
    title: "Electrical Engineering",
    user: "EngineerGuy",
    image_link: "/seed-images/electrical-engineering.jpg",
    body: "Electrical engineering is a field of engineering that generally deals with the study and application of electricity, electronics, and electromagnetism. This field first became an identifiable occupation in the latter half of the 19th century after commercialization of the electric telegraph, the telephone, and electric power distribution and use. Subsequently, broadcasting and recording media made electronics part of daily life. The invention of the transistor, and later the integrated circuit, brought down the cost of electronics to the point they can be used in almost any household object. Electrical engineering has now subdivided into a wide range of subfields including electronics, digital computers, power engineering, telecommunications, control systems, radio-frequency engineering, signal processing, instrumentation, and microelectronics. The subject of electronic engineering is often treated as its own subfield but it intersects with all the other subfields, including the power electronics of power engineering. Electrical engineers typically hold a degree in electrical engineering or electronic engineering. Practicing engineers may have professional certification and be members of a professional body. Such bodies include the Institute of Electrical and Electronics Engineers (IEEE) and the Institution of Engineering and Technology (professional society) (IET). Electrical engineers work in a very wide range of industries and the skills required are likewise variable. These range from basic circuit theory to the management skills required of a project manager. The tools and equipment that an individual engineer may need are similarly variable, ranging from a simple voltmeter to a top end analyzer to sophisticated design and manufacturing software."
  },
  {
    title: "Electromagnetism",
    user: "EngineerGuy",
    image_link: "/seed-images/electromagnetism.jpg",
    body: "Electromagnetism is a branch of physics which involves the study of the electromagnetic force, a type of physical interaction that occurs between electrically charged particles. The electromagnetic force usually shows electromagnetic fields, such as electric fields, magnetic fields, and light. The electromagnetic force is one of the four fundamental interactions in nature. The other three fundamental interactions are the strong interaction, the weak interaction, and gravitation. The word electromagnetism is a compound form of two Greek terms, ἤλεκτρον, ēlektron, 'amber', and μαγνῆτις λίθος magnētis lithos, which means 'magnesian stone', a type of iron ore. The science of electromagnetic phenomena is defined in terms of the electromagnetic force, sometimes called the Lorentz force, which includes both electricity and magnetism as elements of one phenomenon. The electromagnetic force plays a major role in determining the internal properties of most objects encountered in daily life. Ordinary matter takes its form as a result of intermolecular forces between individual molecules in matter. Electrons are bound by electromagnetic wave mechanics into orbitals around atomic nuclei to form atoms, which are the building blocks of molecules. This governs the processes involved in chemistry, which arise from interactions between the electrons of neighboring atoms, which are in turn determined by the interaction between electromagnetic force and the momentum of the electrons. There are numerous mathematical descriptions of the electromagnetic field. In classical electrodynamics, electric fields are described as electric potential and electric current. In Faraday's law, magnetic fields are associated with electromagnetic induction and magnetism, and Maxwell's equations describe how electric and magnetic fields are generated and altered by each other and by charges and currents. The theoretical implications of electromagnetism, in particular the establishment of the speed of light based on properties of the 'medium' of propagation (permeability and permittivity), led to the development of special relativity by Albert Einstein in 1905. Although electromagnetism is considered one of the four fundamental forces, at high energy the weak force and electromagnetism are unified. In the history of the universe, during the quark epoch, the electroweak force split into the electromagnetic and weak forces."
  },
  {
    title: "JavaScript",
    user: "CSPro",
    image_link: "/seed-images/javascript.png",
    body: "JavaScript is a high-level, dynamic, untyped, and interpreted programming language. It has been  standardized in the ECMAScript language specification. Alongside HTML and CSS, it is one of the three essential technologies of World Wide Web content production; the majority of websites employ it and it is supported by all modern Web browsers without plug-ins. JavaScript is prototype-based with first-class functions, making it a multi-paradigm language, supporting object-oriented, imperative, and functional programming styles. It has an API for working with text, arrays, dates and regular expressions, but does not include any I/O, such as networking, storage, or graphics facilities, relying for these upon the host environment in which it is embedded. Despite some naming, syntactic, and standard library similarities, JavaScript and Java are otherwise unrelated and have very different semantics. The syntax of JavaScript is actually derived from C, while the semantics and design are influenced by the Self and Scheme programming languages. JavaScript is also used in environments that are not Web-based, such as PDF documents, site-specific browsers, and desktop widgets. Newer and faster JavaScript virtual machines (VMs) and platforms built upon them have also increased the popularity of JavaScript for server-side Web applications. On the client side, JavaScript has been traditionally implemented as an interpreted language, but more recent browsers perform just-in-time compilation. It is also used in game development, the creation of desktop and mobile applications, and server-side network programming with runtime environments such as Node.js."
  },
  {
    title: "Just-in-time compilation",
    user: "CSPro",
    image_link: "/seed-images/just-in-time-compilation.jpg",
    body: "In computing, just-in-time (JIT) compilation, also known as dynamic translation, is compilation done during execution of a program – at run time – rather than prior to execution. Most often this consists of translation to machine code, which is then executed directly, but can also refer to translation to another format. JIT compilation is a combination of the two traditional approaches to translation to machine code – ahead-of-time compilation (AOT), and interpretation – and combines some advantages and drawbacks of both. Roughly, JIT compilation combines the speed of compiled code with the flexibility of interpretation, with the overhead of an interpreter and the additional overhead of compiling (not just interpreting). JIT compilation is a form of dynamic compilation, and allows adaptive optimization such as dynamic recompilation – thus in theory JIT compilation can yield faster execution than static compilation. Interpretation and JIT compilation are particularly suited for dynamic programming languages, as the runtime system can handle late-bound data types and enforce security guarantees."
  },
  # Added in 2026 so the demo looks lived-in: original explainers, posted
  # days_ago before seeding so they sit below the 2016 articles on the home page.
  {
    title: "Black Holes",
    user: "AstroAmara",
    days_ago: 2,
    image_link: "/seed-images/black-holes.jpg",
    body: <<~TEXT.chomp
      A black hole is a region of space where gravity is so strong that nothing, not even light, can escape once it gets too close. The boundary of that region is called the event horizon. It is not a solid surface but a point of no return: anything that crosses it, whether a gas cloud, a star or a ray of light, can only move further in.

      Most black holes form when a very massive star runs out of fuel. Without the outward push of nuclear fusion, the star's core collapses under its own weight, and if the core is heavy enough, no known force can stop the collapse. These stellar black holes weigh a few to a few dozen times as much as the Sun. At the centers of most large galaxies sit supermassive black holes of millions to billions of solar masses. The one at the center of the Milky Way, Sagittarius A*, is about four million.

      Because black holes give off no light of their own, astronomers find them by their effect on their surroundings: stars orbiting an unseen companion, X-rays from gas heated to millions of degrees as it spirals inward in an accretion disk, and gravitational waves from pairs of black holes merging. In 2019 the Event Horizon Telescope released the first image of a black hole's shadow, in the galaxy M87, and in 2022 it imaged Sagittarius A*.

      Black holes are not cosmic vacuum cleaners. From a distance, a black hole pulls on things exactly as any other object of the same mass would. If the Sun were replaced by a black hole of equal mass, Earth's orbit would not change at all, though it would get very cold.
    TEXT
  },
  {
    title: "Exoplanets",
    user: "AstroAmara",
    days_ago: 19,
    image_link: "/seed-images/exoplanets.png",
    body: <<~TEXT.chomp
      An exoplanet is a planet that orbits a star other than the Sun. The first ones around a Sun-like star were confirmed in 1995, and today more than five thousand are known. Surveys suggest that most stars in the Milky Way have at least one planet.

      Planets are tiny and faint next to their stars, so very few have been photographed directly. Instead, astronomers mostly use indirect methods. The transit method watches for a star to dim slightly when a planet passes in front of it; the Kepler and TESS space telescopes found thousands of planets this way. The radial velocity method measures how a star wobbles back and forth as a planet's gravity tugs on it, which shows up as a tiny shift in the color of the star's light.

      Many exoplanets look nothing like the planets in our solar system. Hot Jupiters are gas giants that circle their stars in just a few days. Super-Earths, planets between Earth and Neptune in size, are among the most common kinds found, yet our solar system has none.

      A major goal is finding planets in the habitable zone, the range of distances from a star where a planet could have liquid water on its surface. The TRAPPIST-1 system, about 40 light-years away, has seven Earth-sized planets, several of them in or near that zone. The James Webb Space Telescope can now study the atmospheres of some of these worlds by examining starlight that filters through them during a transit.
    TEXT
  },
  {
    title: "Quantum Entanglement",
    user: "QuarkQuinn",
    days_ago: 5,
    image_link: "/seed-images/quantum-entanglement.jpg",
    body: <<~TEXT.chomp
      Entanglement is a link between particles in which their properties can only be described together, not one at a time. When two particles are entangled, measuring one immediately tells you what a matching measurement of the other will show, no matter how far apart they are.

      Take two entangled photons whose polarizations are guaranteed to match. Before measurement, neither photon has a definite polarization. Measure one and find it vertical, and the other, whether it is across the lab or across a continent, will also be found vertical if measured the same way. Einstein called this "spooky action at a distance" and suspected that the particles secretly carried predetermined answers all along.

      In 1964 John Bell showed that this question could be tested. If particles carried hidden answers, the agreement between measurements made at different angles could only be so strong; this limit is known as Bell's inequality. Experiments starting in the 1970s, and loophole-free tests in 2015, found agreement stronger than that limit, just as quantum mechanics predicts. Alain Aspect, John Clauser and Anton Zeilinger shared the 2022 Nobel Prize in Physics for this work.

      Entanglement cannot be used to send messages faster than light. Each side's results on their own look completely random; the pattern only appears when the two sides compare notes over an ordinary channel. Even so, entanglement is a key resource for quantum computing and for quantum key distribution, which can reveal an eavesdropper on a communication link.
    TEXT
  },
  {
    title: "The Higgs Boson",
    user: "QuarkQuinn",
    days_ago: 26,
    image_link: "/seed-images/higgs-boson.jpg",
    body: <<~TEXT.chomp
      The Higgs boson is an elementary particle discovered in 2012 at CERN's Large Hadron Collider. It was the last missing piece of the Standard Model, the theory that describes all known elementary particles and three of the four fundamental forces.

      The particle matters less than what it reveals: the Higgs field, which fills all of space. Elementary particles such as electrons and quarks get their mass by interacting with this field. Particles that interact strongly with it, like the top quark, are heavy; particles that do not interact with it at all, like the photon, are massless. The Higgs boson is a ripple in the field, and finding it proved the field is real.

      Most of the mass of everyday matter does not come from the Higgs field directly, though. Protons and neutrons are made of quarks whose Higgs-given masses add up to only about one percent of the total. The rest comes from the energy of the strong force that binds the quarks together, through Einstein's E = mc².

      Making a Higgs boson takes enormous energy, and it decays into other particles in less than a trillionth of a billionth of a second. Physicists at the ATLAS and CMS experiments sifted through the debris of trillions of proton collisions to find a small excess of events at a mass of about 125 GeV. Peter Higgs and François Englert, who predicted the mechanism in 1964, shared the 2013 Nobel Prize in Physics.
    TEXT
  },
  {
    title: "Neuroplasticity",
    user: "NeuroNadia",
    days_ago: 8,
    image_link: "/seed-images/neuroplasticity.jpg",
    body: <<~TEXT.chomp
      Neuroplasticity is the brain's ability to change its structure and function in response to experience. For much of the twentieth century, scientists believed the adult brain was mostly fixed. We now know it keeps rewiring itself throughout life.

      The basic unit of change is the synapse, the junction where one neuron passes a signal to another. When two connected neurons are repeatedly active together, the connection between them tends to strengthen, an idea often summarized as "neurons that fire together wire together." Connections that go unused tend to weaken and can be pruned away. Learning a skill, from juggling to a new language, physically reshapes these networks.

      Plasticity also works on a larger scale. In people who lose their sight early in life, parts of the visual cortex can be recruited to process touch and sound, which helps some blind people read Braille quickly. After a stroke, other regions of the brain can gradually take over some of the work of the damaged area, which is why rehabilitation and practice matter so much for recovery.

      The brain is most plastic in childhood, during critical periods when certain abilities develop most easily. That is part of why young children pick up the sounds of a new language more easily than adults. But plasticity never switches off, and sleep, exercise and challenging practice all appear to support it at any age.
    TEXT
  },
  {
    title: "Plate Tectonics",
    user: "GeoGabe",
    days_ago: 12,
    image_link: "/seed-images/plate-tectonics.png",
    body: <<~TEXT.chomp
      Earth's outer shell is broken into seven or eight major plates, plus many smaller ones, that slowly move relative to each other. The plates are pieces of the lithosphere, the rigid layer made of the crust and the uppermost mantle, and they ride on a hotter, softer layer beneath called the asthenosphere.

      Plates move a few centimeters per year, roughly as fast as your fingernails grow. Most of the action happens at their edges. At divergent boundaries, such as the Mid-Atlantic Ridge, plates pull apart and molten rock rises to make new ocean floor. At convergent boundaries, plates collide. Where an ocean plate meets another plate, the denser one dives into the mantle in a process called subduction, building chains of volcanoes like the Andes or Japan. Where two continents collide, neither sinks easily, and the crust crumples into mountain ranges like the Himalayas. At transform boundaries, such as California's San Andreas Fault, plates grind past each other sideways.

      The idea grew out of Alfred Wegener's 1912 proposal of continental drift. He noticed that the coastlines of South America and Africa fit together like puzzle pieces and that the same fossils appear on both sides of the Atlantic. Most geologists rejected the idea because he could not explain what moved the continents. In the 1960s, maps of the sea floor showed new crust forming at mid-ocean ridges, and plate tectonics became the foundation of modern geology.

      Plate tectonics explains why most earthquakes and volcanoes are concentrated in narrow belts, such as the Ring of Fire around the Pacific Ocean, rather than scattered randomly across the globe.
    TEXT
  },
  {
    title: "The Greenhouse Effect",
    user: "ClimateCal",
    days_ago: 3,
    image_link: "/seed-images/greenhouse-effect.jpg",
    body: <<~TEXT.chomp
      The greenhouse effect is the process by which gases in a planet's atmosphere trap heat and keep the surface warmer than it would otherwise be. Without it, Earth's average surface temperature would be about -18 °C instead of the roughly 15 °C we enjoy.

      Sunlight reaches Earth mostly as visible light, which passes through the atmosphere easily and warms the ground and oceans. The warm surface then gives off energy as infrared radiation. Gases such as water vapor, carbon dioxide and methane absorb some of that infrared and send it back out in all directions, including back toward the surface. The main gases in air, nitrogen and oxygen, are almost transparent to infrared and do not contribute.

      The natural greenhouse effect is essential for life. The concern is the extra warming caused by human activity. Burning coal, oil and gas has raised the concentration of carbon dioxide from about 280 parts per million before the Industrial Revolution to more than 420 today, higher than at any time in at least 800,000 years. Earth's average temperature has already risen by more than 1 °C.

      Water vapor is the most abundant greenhouse gas, but how much the air holds depends on temperature: warmer air holds more. That makes water vapor a feedback rather than a driver. Carbon dioxide acts as the control knob, and the extra water vapor that follows any warming amplifies the change.
    TEXT
  },
  {
    title: "Ocean Acidification",
    user: "MarineMaya",
    days_ago: 15,
    image_link: "/seed-images/ocean-acidification.jpg",
    body: <<~TEXT.chomp
      The ocean absorbs roughly a quarter of the carbon dioxide that people release into the air each year. That slows climate change, but it comes at a cost: when carbon dioxide dissolves in seawater, it forms carbonic acid, and the water becomes more acidic.

      Seawater is still slightly basic, with a pH of about 8.1, so it is not turning into acid. But it is moving in that direction. Surface ocean pH has dropped by about 0.1 since the Industrial Revolution. Because the pH scale is logarithmic, that small-looking change means about 30 percent more hydrogen ions in the water.

      The biggest effect is on creatures that build shells and skeletons from calcium carbonate, such as corals, oysters, clams, sea urchins and some plankton. The extra hydrogen ions bind to carbonate ions, leaving fewer of the building blocks these animals need. They must spend more energy to grow, and in very corrosive water, existing shells can start to dissolve. Oyster hatcheries in the Pacific Northwest saw mass die-offs of larvae in the late 2000s that were traced to acidic water welling up from the deep ocean.

      Pteropods, tiny swimming snails nicknamed sea butterflies, are especially sensitive, and they are an important food for fish such as salmon. Changes at the bottom of the food web can ripple all the way up.
    TEXT
  },
  {
    title: "CRISPR Gene Editing",
    user: "BioChemBea",
    days_ago: 6,
    image_link: "/seed-images/crispr.jpg",
    body: <<~TEXT.chomp
      CRISPR is a tool that lets scientists edit DNA at precise locations, much like the find-and-replace feature in a word processor. It has transformed biology since it was adapted for gene editing in 2012, and Jennifer Doudna and Emmanuelle Charpentier received the 2020 Nobel Prize in Chemistry for developing it.

      The system was borrowed from bacteria. Bacteria store snippets of DNA from viruses that have attacked them in a region of their genome called CRISPR. If the same virus returns, the bacterium makes RNA copies of those snippets, and an enzyme called Cas9 uses them as guides to find and cut the matching viral DNA.

      Scientists realized they could give Cas9 any guide they wanted. A guide about 20 letters long is enough to direct it to a single spot in a genome of billions of letters. After Cas9 cuts both strands of the DNA, the cell's own repair machinery takes over. Repairs are often sloppy, which can switch a gene off, or researchers can supply a template so the cell copies in a new sequence.

      In 2023, the first CRISPR-based therapy was approved to treat sickle cell disease. It edits a patient's own blood stem cells outside the body so that they make a form of hemoglobin normally produced only before birth. Editing the DNA of embryos, which would be passed down to future generations, remains highly controversial and is banned in many countries.
    TEXT
  },
  {
    title: "mRNA Vaccines",
    user: "BioChemBea",
    days_ago: 22,
    image_link: "/seed-images/mrna-vaccines.png",
    body: <<~TEXT.chomp
      An mRNA vaccine teaches the immune system to recognize a germ by giving cells temporary instructions to make one harmless piece of it. The first mRNA vaccines were authorized in 2020 against COVID-19, but they were built on decades of earlier research.

      Messenger RNA, or mRNA, is the molecule cells normally use to carry instructions from DNA to the machinery that builds proteins. A COVID-19 mRNA vaccine carries instructions for the spike protein that sits on the surface of the coronavirus. After the injection, cells near the site read the instructions, build copies of the spike protein and display them. The immune system sees the unfamiliar protein and makes antibodies and immune cells that will recognize the real virus later.

      The mRNA never enters the cell nucleus, where DNA is kept, and it cannot change a person's genes. It is also fragile: cells break it down within days. To survive long enough to work, it is wrapped in tiny bubbles of fat called lipid nanoparticles.

      A key breakthrough came from Katalin Karikó and Drew Weissman, who found that swapping one of mRNA's building blocks for a slightly modified version kept the immune system from destroying it before it could be read. They received the 2023 Nobel Prize in Physiology or Medicine. Because a new mRNA vaccine mostly requires writing a new sequence, the approach could make it much faster to respond to future outbreaks.
    TEXT
  },
  {
    title: "Public-Key Cryptography",
    user: "CSPro",
    days_ago: 10,
    image_link: "/seed-images/public-key-cryptography.jpg",
    body: <<~TEXT.chomp
      Public-key cryptography lets two people communicate securely without ever having met to agree on a secret password. It protects almost everything you do online, from the padlock in your browser's address bar to messaging apps and software updates.

      Each user has a pair of mathematically linked keys. The public key can be shared with anyone, and the private key is kept secret. Anything locked with the public key can only be unlocked with the matching private key. So if Alice wants to send Bob a secret, she looks up Bob's public key and encrypts her message with it, and only Bob can read it, even if everyone else saw the message on its way.

      The system works because of one-way functions: math problems that are easy to do but extremely hard to undo. In RSA, one of the first such systems, the public key comes from multiplying two very large prime numbers together. Multiplying them takes a computer a fraction of a second; recovering the two primes from the product would take all of today's computers far longer than the age of the universe.

      The same keys can also work in reverse to make digital signatures. Bob can sign a message with his private key, and anyone can use his public key to check that the message really came from him and was not altered.

      Large quantum computers could one day break RSA and similar systems, so researchers have designed new post-quantum algorithms based on different math problems. The US standards agency NIST published the first of these standards in 2024.
    TEXT
  },
  {
    title: "Lithium-Ion Batteries",
    user: "EngineerGuy",
    days_ago: 17,
    image_link: "/seed-images/lithium-ion-batteries.jpg",
    body: <<~TEXT.chomp
      Lithium-ion batteries power phones, laptops and electric cars. They store a lot of energy for their weight, can be recharged hundreds or thousands of times, and lose only a little charge when sitting unused.

      Every battery cell has two electrodes separated by an electrolyte. In a typical lithium-ion cell, the negative electrode is made of graphite and the positive electrode is a metal oxide containing lithium. When the battery charges, lithium ions are pulled out of the metal oxide, travel through the electrolyte and tuck themselves between the layers of graphite. When it discharges, the ions flow back, and the electrons they left behind travel through the outside circuit to meet them, powering your device along the way.

      A thin porous sheet called the separator keeps the two electrodes from touching while letting ions pass through. If it is damaged, the cell can short-circuit internally, heat up and set off thermal runaway, a chain reaction that can cause fires. That is why damaged or swollen batteries should never be charged.

      Batteries wear out because every cycle causes small, irreversible side reactions that use up lithium and damage the electrodes. Heat and keeping a battery at 100 percent charge for long periods speed this up. John Goodenough, M. Stanley Whittingham and Akira Yoshino received the 2019 Nobel Prize in Chemistry for developing the lithium-ion battery.
    TEXT
  }
]

# Cover images are served from public/seed-images, so seeds and the visual
# baselines depend on no third-party host. image_link is re-applied to existing
# articles so a deployed database picks up a moved image.
articles = articles.to_h do |attrs|
  article = Article.find_or_create_by!(title: attrs[:title]) do |a|
    a.user = users.fetch(attrs[:user])
    a.body = attrs[:body]
    a.created_at = attrs[:days_ago].days.ago if attrs[:days_ago]
  end
  article.update!(image_link: attrs[:image_link])
  [ article.title, article ]
end

# [ article title, username, body, optional [ likes, dislikes ] ]
comments = [
  [ "Rocket Engines", "EngineerGuy", "Great article!", [ 3, 0 ] ],
  [ "Rocket Engines", "CSPro", "I'd love to see some more annotations on this!", [ 2, 0 ] ],
  [ "Rocket Engines", "guest_user", "Thanks" ],
  [ "Specific Impulse", "CSPro", "This article is very interesting.", [ 1, 0 ] ],
  [ "Specific Impulse", "guest_user", "Merge this with Rocket Engines?", [ 2, 1 ] ],
  [ "Electrical Engineering", "EngineerGuy", "Come check out my article", [ 0, 3 ] ],
  [ "Electrical Engineering", "CSPro", "I'd like to see more like this." ],
  [ "Electrical Engineering", "guest_user", "Excellent!" ],
  [ "Electromagnetism", "guest_user", "Wow!" ],
  [ "JavaScript", "guest_user", "I'll share this with friends." ],
  [ "JavaScript", "CSPro", "This is relevant to my interests." ],
  [ "Just-in-time compilation", "guest_user", "This is very well written." ],
  [ "Just-in-time compilation", "EngineerGuy", "I don't understand this at all. Need more annotations.", [ 1, 2 ] ],
  [ "Just-in-time compilation", "TheRocketeer", "First.", [ 0, 5 ] ],
  [ "Specific Impulse", "QuarkQuinn", "Ion engines are such a good example of high efficiency but low thrust.", [ 2, 0 ] ],
  [ "Electrical Engineering", "BioChemBea", "Would love a follow-up on how the power grid works.", [ 3, 0 ] ],
  [ "Electromagnetism", "AstroAmara", "The annotation on electric fields is really clear.", [ 1, 0 ] ],
  [ "JavaScript", "NeuroNadia", "Can someone annotate \"untyped\"? Not sure what that means here." ],
  [ "Just-in-time compilation", "QuarkQuinn", "The book translation annotation is a great analogy.", [ 2, 0 ] ],
  [ "Black Holes", "MarineMaya", "\"Though it would get very cold\" made me laugh. Great explainer.", [ 4, 0 ] ],
  [ "Black Holes", "GeoGabe", "How do we know the mass of Sagittarius A* so precisely?", [ 2, 0 ] ],
  [ "Black Holes", "AstroAmara", "By tracking stars that orbit it. One star, S2, goes around every 16 years, and the size and speed of its orbit give the mass.", [ 5, 0 ] ],
  [ "Black Holes", "TheRocketeer", "Could you add something about Hawking radiation?", [ 1, 0 ] ],
  [ "Exoplanets", "NeuroNadia", "Seven Earth-sized planets around one star is wild.", [ 3, 0 ] ],
  [ "Exoplanets", "EngineerGuy", "How small a dip in brightness can these telescopes detect?" ],
  [ "Exoplanets", "AstroAmara", "An Earth-sized planet crossing a Sun-like star dims it by less than a hundredth of a percent. Kepler was built to see exactly that.", [ 3, 0 ] ],
  [ "Quantum Entanglement", "EngineerGuy", "Best explanation of Bell's theorem I've read.", [ 4, 0 ] ],
  [ "Quantum Entanglement", "MarineMaya", "So the particles don't have a value until they are measured? That's so strange." ],
  [ "Quantum Entanglement", "QuarkQuinn", "That's the standard view, yes. Bell tests rule out the simplest alternatives, where the answers were set in advance.", [ 3, 0 ] ],
  [ "Quantum Entanglement", "GeoGabe", "This is philosophy, not science.", [ 0, 4 ] ],
  [ "The Higgs Boson", "ClimateCal", "Never knew most of my mass comes from the strong force. Mind blown." ],
  [ "The Higgs Boson", "TheRocketeer", "Has the LHC found anything beyond the Standard Model since?", [ 1, 0 ] ],
  [ "The Higgs Boson", "QuarkQuinn", "Not yet. There have been many searches, but no confirmed new particles so far.", [ 2, 0 ] ],
  [ "Neuroplasticity", "GeoGabe", "Encouraging for those of us learning a language in our thirties.", [ 3, 0 ] ],
  [ "Neuroplasticity", "NeuroNadia", "Absolutely. It's harder than at age five, but very doable.", [ 2, 0 ] ],
  [ "Neuroplasticity", "CSPro", "Do brain-training apps actually help?" ],
  [ "Neuroplasticity", "EngineerGuy", "From what I've read, they mostly make you better at the app.", [ 2, 1 ] ],
  [ "Plate Tectonics", "TheRocketeer", "Do other planets have plate tectonics?" ],
  [ "Plate Tectonics", "GeoGabe", "As far as we know, Earth is the only planet with active plate tectonics today. Venus and Mars show other styles of tectonics.", [ 3, 0 ] ],
  [ "Plate Tectonics", "QuarkQuinn", "Wegener's story is a great lesson in how science changes its mind.", [ 4, 0 ] ],
  [ "The Greenhouse Effect", "MarineMaya", "The control knob framing is really useful.", [ 2, 0 ] ],
  [ "The Greenhouse Effect", "CSPro", "Where does the -18 °C number come from?" ],
  [ "The Greenhouse Effect", "ClimateCal", "It's the temperature at which Earth would radiate away as much energy as it absorbs from the Sun if the air didn't absorb any infrared. A simple energy balance.", [ 3, 0 ] ],
  [ "The Greenhouse Effect", "TheRocketeer", "Climate always changes, this is nothing new.", [ 1, 5 ] ],
  [ "Ocean Acidification", "ClimateCal", "Acidification is the less famous twin of warming. Glad to see it covered here.", [ 3, 0 ] ],
  [ "Ocean Acidification", "AstroAmara", "Is anything being done to protect oyster farms?" ],
  [ "Ocean Acidification", "MarineMaya", "Some hatcheries now monitor the water and add buffering minerals when it turns corrosive.", [ 2, 0 ] ],
  [ "CRISPR Gene Editing", "QuarkQuinn", "The word processor comparison is perfect.", [ 2, 0 ] ],
  [ "CRISPR Gene Editing", "EngineerGuy", "How do they make sure it doesn't cut in the wrong place?", [ 1, 0 ] ],
  [ "CRISPR Gene Editing", "BioChemBea", "Those are called off-target edits. Careful guide design helps, and newer versions of Cas9 are much more precise.", [ 3, 0 ] ],
  [ "mRNA Vaccines", "NeuroNadia", "Clear and calm. This is how science should be explained.", [ 4, 0 ] ],
  [ "mRNA Vaccines", "GeoGabe", "Is anyone working on mRNA vaccines for other diseases?" ],
  [ "mRNA Vaccines", "BioChemBea", "Yes. An mRNA vaccine for RSV has been approved, and flu and some cancers are being studied.", [ 3, 0 ] ],
  [ "Public-Key Cryptography", "AstroAmara", "The mailbox annotation finally made this click for me.", [ 2, 0 ] ],
  [ "Public-Key Cryptography", "TheRocketeer", "How long until quantum computers can break this?" ],
  [ "Public-Key Cryptography", "CSPro", "Nobody knows. Estimates range from about a decade to never, which is why the switch is starting now.", [ 3, 0 ] ],
  [ "Lithium-Ion Batteries", "QuarkQuinn", "Didn't know about the 100 percent thing. Changing my phone settings now.", [ 2, 0 ] ],
  [ "Lithium-Ion Batteries", "BioChemBea", "Will solid-state batteries replace these?" ],
  [ "Lithium-Ion Batteries", "EngineerGuy", "Maybe in cars eventually. They swap the liquid electrolyte for a solid one, which should be safer, but they are hard to make at scale.", [ 2, 0 ] ]
]

comment_counts = Hash.new(0)
comment_votes = comments.filter_map do |title, username, body, votes|
  article = articles.fetch(title)
  hours = 7 * (comment_counts[title] += 1)
  comment = Comment.find_or_create_by!(article: article, user: users.fetch(username), body: body) do |c|
    c.created_at = seeded_at.(article.created_at, hours)
  end
  [ comment, votes ] if votes
end

# Offsets are UTF-16 code units into the article body (see docs/api.md). The
# legacy offsets were computed with JS indexOf, which counts the same units, so
# they port unchanged; db/seeds is checked against the new validations in
# test/integration/seeds_test.rb.
annotations = [
  [ "Rocket Engines", "TheRocketeer", 994, 13,
    "A maneuver in which a rocket falls into a gravitational well, and then accelerates when its fall reaches maximum speed." ],
  [ "Rocket Engines", "EngineerGuy", 0, 221,
    "A garden hose shows how moving fluid can create a force. When a hose is turned up the hose will snake around unless it is held still. The exiting water is creating a force on the hose just like how the rocket engine gases push on the rocket engine." ],
  [ "Specific Impulse", "TheRocketeer", 0, 299,
    "Specific impulse is a useful value to compare rocket or jet engines. It is used much like miles per gallon or liters per 100 kilometers is used to compare cars. An engine with a higher specific impulse uses fuel better. This means that the same amount of fuel lets the rocket go faster after all fuel is depleted." ],
  [ "Specific Impulse", "guest_user", 603, 580,
    "A rocket engine with a higher specific impulse doesn't mean it's 'more powerful'. That is, it will not make the rocket accelerate harder. In fact, the designs for engines with the highest specific impulse, like ion engines, are the 'weakest' of all types of engines. They accelerate the rocket slowly but steadily over a long period of time using only a tiny amount of fuel." ],
  [ "Electrical Engineering", "EngineerGuy", 0, 151,
    "Electrical engineers are engineers who develop (think and make) different things that use electricity in a helpful way. They fix or design new and better ways of using devices that use electricity." ],
  [ "Electromagnetism", "guest_user", 1489, 409,
    "Electric fields can be drawn as arrows. The arrows point which way a positive particle, like a proton, will be pushed if it's in the field. Negative particles, like electrons, will go in the opposite direction as the arrows. In an electric field, arrows will point away from positive particles, and towards negative ones. So, a proton in an electric field would move away from another proton, or towards an electron." ],
  [ "JavaScript", "guest_user", 16, 10,
    "A programming language is \"high-level\" when it hides or takes care of some programming details, making the process of developing a program simpler and more understandable relative to a lower-level language." ],
  [ "JavaScript", "CSPro", 162, 4,
    "HyperText Markup Language, commonly referred to as HTML, is the standard language used to create web pages." ],
  [ "JavaScript", "CSPro", 171, 3,
    "Cascading Style Sheets (CSS) is a style sheet language used for describing the presentation of a document written in a markup language." ],
  [ "Just-in-time compilation", "guest_user", 322, 151,
    "AOT versus interpretation is like translating an entire book to another language versus translating individual sentences of a book to another language." ],
  [ "Rocket Engines", "EngineerGuy", 305, 26,
    "Compressed air, for example." ],
  [ "Rocket Engines", "CSPro", 572, 180,
    "Go as fast as possible as quickly as possible." ],
  [ "Specific Impulse", "TheRocketeer", 309, 16,
    "The slug is a unit of mass associated with Imperial units and United States customary units. It is a mass that accelerates by 1 ft/s2 when a force of one pound (lbF) is exerted on it. One slug has a mass of 32.174049 lbm or 14.593903 kg based on standard gravity, the international foot, and the avoirdupois pound." ],
  [ "Specific Impulse", "guest_user", 522, 22,
    "gravitational constant = 6.67408 × 10-11 m3 kg-1 s-2" ],
  [ "Electrical Engineering", "TheRocketeer", 1303, 4,
    "Institute of Electrical and Electronics Engineers" ],
  [ "Electrical Engineering", "EngineerGuy", 1034, 20,
    "Probably would have been better off as mechanical engineers." ],
  [ "Electrical Engineering", "guest_user", 433, 165,
    "To say the least!" ],
  [ "Electromagnetism", "guest_user", 549, 8,
    "Amber in Greek, as the article states" ],
  [ "Electromagnetism", "EngineerGuy", 72, 21,
    "The force of electromanetisim" ],
  [ "Electromagnetism", "guest_user", 295, 80,
    "Articles on the other three fundamental interactions are coming soon!" ],
  [ "JavaScript", "guest_user", 117, 10,
    "ECMAScript (or ES) is a trademarked scripting-language specification standardized by Ecma International in ECMA-262 and ISO/IEC 16262. Well-known implementations of the language, such as JavaScript, JScript and ActionScript have come into wide use for client-side scripting on the Web." ],
  [ "JavaScript", "guest_user", 260, 169,
    "Meaning, it's awesome." ],
  [ "Just-in-time compilation", "guest_user", 136, 8,
    "In a reduced version that can be run but not changed." ]
]

annotations.each do |title, username, start, length, body|
  article = articles.fetch(title)
  Annotation.find_by(article: article, selection_start: start, selection_length: length) ||
    Annotation.create_serialized!(article: article, user: users.fetch(username),
      selection_start: start, selection_length: length, body: body)
end

# [ article title, annotation selection_start, username, body ]
improvements = [
  [ "Rocket Engines", 994, "guest_user", "Inaccurate description" ],
  [ "Rocket Engines", 994, "CSPro", "This is too complex" ],
  [ "Rocket Engines", 994, "guest_user", "Need more detail" ],
  [ "Rocket Engines", 0, "TheRocketeer", "Do you have a source for this?" ],
  [ "Specific Impulse", 0, "CSPro", "This is misleading" ],
  [ "Specific Impulse", 603, "TheRocketeer", "Great explanation!" ],
  [ "Electrical Engineering", 0, "guest_user", "Can you expand on this, please?" ],
  [ "Electromagnetism", 1489, "CSPro", "Thanks!" ],
  [ "JavaScript", 16, "guest_user", "Needs more detail" ],
  [ "JavaScript", 162, "guest_user", "Too dense." ],
  [ "JavaScript", 162, "guest_user", "I like this explanation" ],
  [ "JavaScript", 171, "guest_user", "Needs more detail" ],
  [ "Just-in-time compilation", 322, "guest_user", "Too dense." ],
  [ "Rocket Engines", 305, "guest_user", "I like this explanation" ],
  [ "Rocket Engines", 572, "guest_user", "Inaccurate description" ],
  [ "Specific Impulse", 309, "CSPro", "This is too complex" ],
  [ "Specific Impulse", 522, "guest_user", "Need more detail" ],
  [ "Electrical Engineering", 1303, "TheRocketeer", "Do you have a source for this?" ],
  [ "Specific Impulse", 603, "CSPro", "This is misleading" ],
  [ "Specific Impulse", 0, "TheRocketeer", "Great explanation!" ],
  [ "Rocket Engines", 0, "guest_user", "Can you expand on this, please?" ],
  [ "Electrical Engineering", 1034, "CSPro", "Thanks!" ]
]

improvements.each do |title, start, username, body|
  annotation = articles.fetch(title).annotations.find_by!(selection_start: start)
  Improvement.find_or_create_by!(annotation: annotation, user: users.fetch(username), body: body)
end

# Annotations added in 2026 name the passage they explain instead of its
# offsets; each phrase must occur exactly once in its article.
# [ article title, username, annotated phrase, body ]
phrase_annotations = [
  [ "Black Holes", "QuarkQuinn", "event horizon",
    "Imagine a river flowing toward a waterfall, getting faster the closer it gets. Far upstream you can swim away. Past a certain line the water moves faster than you can ever swim, so you go over no matter what. The event horizon is that line, and the swimming speed is the speed of light." ],
  [ "Black Holes", "CSPro", "accretion disk",
    "Gas falling toward a black hole doesn't drop straight in. It swirls around like water circling a drain, and rubbing between the layers heats it until it glows." ],
  [ "Black Holes", "TheRocketeer", "Black holes are not cosmic vacuum cleaners.",
    "A black hole only pulls harder than a star if you get really close to it. From far away, its pull is the same as anything else that weighs the same." ],
  [ "Exoplanets", "TheRocketeer", "transit method",
    "Hold a coin in front of a flashlight far away and the light gets a tiny bit dimmer. Astronomers watch stars for that tiny dimming, repeating on a regular rhythm." ],
  [ "Exoplanets", "QuarkQuinn", "radial velocity method",
    "A planet and its star both circle a shared balance point, like a big dog on a leash swinging its owner around a little. We can't see the planet, but we can see the star wobble." ],
  [ "Exoplanets", "ClimateCal", "habitable zone",
    "The Goldilocks zone: not so close to the star that water boils away, and not so far that it all freezes." ],
  [ "Quantum Entanglement", "NeuroNadia", "spooky action at a distance",
    "Einstein thought this was too weird to be true and that the theory must be missing something. Experiments later showed the weirdness is real." ],
  [ "Quantum Entanglement", "CSPro", "Bell's inequality",
    "It's a scoreboard. If the particles were secretly carrying instructions, they could only agree so often. Real entangled particles agree more often than any set of instructions allows." ],
  [ "Quantum Entanglement", "AstroAmara", "cannot be used to send messages faster than light",
    "Each person just sees a random list of results, like coin flips. Only when they call each other and compare lists do they notice the matches, and that call can't go faster than light." ],
  [ "The Higgs Boson", "EngineerGuy", "the Higgs field, which fills all of space",
    "Picture a crowded party. Someone nobody knows walks through the room easily, but a celebrity gets mobbed and slows down. The crowd is the Higgs field, and getting mobbed is what having mass looks like." ],
  [ "The Higgs Boson", "AstroAmara", "about one percent of the total",
    "So most of your weight isn't Higgs mass. It is mostly the energy of quarks being held together very tightly." ],
  [ "The Higgs Boson", "CSPro", "125 GeV",
    "GeV is a unit of energy that physicists also use for mass. A proton is about 1 GeV, so the Higgs weighs about as much as 130 protons." ],
  [ "Neuroplasticity", "ClimateCal", "synapse",
    "A tiny gap between two brain cells. The first cell squirts chemical messengers across it to pass the message along." ],
  [ "Neuroplasticity", "MarineMaya", "neurons that fire together wire together",
    "Like a path across a grassy field: the more often people walk it, the clearer and easier it gets. Paths nobody uses grow over." ],
  [ "Neuroplasticity", "BioChemBea", "critical periods",
    "Windows of time when the brain is especially ready to learn a certain thing, like a door that is wide open at first and later only opens partway." ],
  [ "Plate Tectonics", "NeuroNadia", "asthenosphere",
    "Think of very thick, warm caramel. It's solid rock, but over millions of years it can slowly flow." ],
  [ "Plate Tectonics", "ClimateCal", "roughly as fast as your fingernails grow",
    "Slow for a day, but over 100 million years it adds up to thousands of kilometers. That's how the Atlantic Ocean opened up." ],
  [ "Plate Tectonics", "AstroAmara", "subduction",
    "One plate slides under the other, like a rug being pushed under a door. Water carried down with the sinking plate helps the rock above it melt, and that melted rock rises up to make volcanoes." ],
  [ "The Greenhouse Effect", "GeoGabe", "infrared radiation",
    "Heat you can't see. It's what you feel on your face from a campfire, even with your eyes closed." ],
  [ "The Greenhouse Effect", "QuarkQuinn", "send it back out in all directions",
    "Like a blanket. It doesn't make heat; it just keeps the heat you already have from leaving so fast." ],
  [ "The Greenhouse Effect", "NeuroNadia", "feedback rather than a driver",
    "Like a microphone held too close to a speaker. The squeal makes itself louder, but something else had to start the sound." ],
  [ "Ocean Acidification", "BioChemBea", "the pH scale is logarithmic",
    "Each step on the pH scale is ten times bigger than the one before. So a small change in the number is a big change in the water." ],
  [ "Ocean Acidification", "EngineerGuy", "calcium carbonate",
    "The same stuff as chalk and limestone. Sea creatures pull it out of the water to build their shells." ],
  [ "Ocean Acidification", "QuarkQuinn", "sea butterflies",
    "Snails that swim by flapping two little wings made from their foot. Their shells can be as thin as paper." ],
  [ "CRISPR Gene Editing", "GeoGabe", "an enzyme called Cas9",
    "A pair of molecular scissors. On its own it doesn't know where to cut; the guide is a note telling it where." ],
  [ "CRISPR Gene Editing", "TheRocketeer", "A guide about 20 letters long",
    "DNA is written with four letters: A, T, C and G. A 20-letter string is so specific that it usually matches only one place, like searching a whole library for one exact sentence." ],
  [ "CRISPR Gene Editing", "NeuroNadia", "a form of hemoglobin normally produced only before birth",
    "Babies in the womb make a different kind of hemoglobin. Sickle cell disease affects the adult kind, so switching the baby kind back on works around the problem." ],
  [ "mRNA Vaccines", "CSPro", "the spike protein that sits on the surface of the coronavirus",
    "The little spikes all over the virus that it uses to grab onto our cells. If your body learns their shape, it can grab the virus first." ],
  [ "mRNA Vaccines", "TheRocketeer", "it cannot change a person's genes",
    "The instructions are read like a recipe card and then thrown away. They never go into the cookbook, which is your DNA." ],
  [ "mRNA Vaccines", "ClimateCal", "lipid nanoparticles",
    "Tiny bubbles of fat, like a soap bubble around the message, that protect it and help it slip into cells." ],
  [ "Public-Key Cryptography", "MarineMaya", "a pair of mathematically linked keys",
    "Think of a mailbox with a slot. Anyone can drop a letter in (the public key), but only the owner has the key that opens it (the private key)." ],
  [ "Public-Key Cryptography", "BioChemBea", "one-way functions",
    "Like mixing paint. Mixing blue and yellow into green is easy. Getting the exact blue and yellow back out of the green is practically impossible." ],
  [ "Public-Key Cryptography", "EngineerGuy", "digital signatures",
    "Like a wax seal that only you can make but anyone can recognize." ],
  [ "Lithium-Ion Batteries", "AstroAmara", "tuck themselves between the layers of graphite",
    "Graphite is like a stack of paper. Lithium ions slide in between the sheets when you charge and slide back out when you use the battery." ],
  [ "Lithium-Ion Batteries", "GeoGabe", "thermal runaway",
    "When getting hot makes the battery even hotter, which makes it hotter still, like a snowball rolling downhill." ],
  [ "Lithium-Ion Batteries", "CSPro", "keeping a battery at 100 percent charge",
    "That's why many phones have a setting that stops charging at 80 percent." ]
]

phrase_annotations.each_with_index do |(title, username, phrase, body), index|
  article = articles.fetch(title)
  start, length = utf16_range.(article.body, phrase)
  Annotation.find_by(article: article, selection_start: start, selection_length: length) ||
    Annotation.create_serialized!(article: article, user: users.fetch(username),
      selection_start: start, selection_length: length, body: body,
      created_at: seeded_at.(article.created_at, 2 + index % 3 * 5))
end

# [ article title, annotated phrase, username, body ]
phrase_improvements = [
  [ "Exoplanets", "habitable zone", "GeoGabe", "Worth adding that being in the zone doesn't guarantee water. Venus sits near the inner edge and is bone dry." ],
  [ "Exoplanets", "transit method", "MarineMaya", "I like this explanation" ],
  [ "The Higgs Boson", "the Higgs field, which fills all of space", "MarineMaya", "Great analogy, but doesn't it make mass sound like friction? Maybe say it's only a picture." ],
  [ "The Higgs Boson", "the Higgs field, which fills all of space", "NeuroNadia", "I like this explanation" ],
  [ "Neuroplasticity", "neurons that fire together wire together", "QuarkQuinn", "Maybe mention this is called Hebbian learning, so readers can look it up." ],
  [ "Plate Tectonics", "subduction", "MarineMaya", "Great explanation!" ],
  [ "The Greenhouse Effect", "send it back out in all directions", "EngineerGuy", "Is the blanket analogy fully right? A blanket also stops air from carrying heat away." ],
  [ "The Greenhouse Effect", "send it back out in all directions", "ClimateCal", "Fair point, it's a picture rather than the mechanism. The infrared part is what matters here." ],
  [ "Ocean Acidification", "the pH scale is logarithmic", "CSPro", "Maybe compare it to the earthquake magnitude scale, which people already know." ],
  [ "CRISPR Gene Editing", "an enzyme called Cas9", "AstroAmara", "I like this explanation" ],
  [ "mRNA Vaccines", "it cannot change a person's genes", "GeoGabe", "Great explanation!" ],
  [ "Public-Key Cryptography", "one-way functions", "QuarkQuinn", "The paint analogy usually describes Diffie-Hellman key exchange rather than RSA. Still helpful, though." ],
  [ "Lithium-Ion Batteries", "thermal runaway", "ClimateCal", "Need more detail" ]
]

phrase_improvements.each_with_index do |(title, phrase, username, body), index|
  article = articles.fetch(title)
  start, = utf16_range.(article.body, phrase)
  annotation = article.annotations.find_by!(selection_start: start)
  Improvement.find_or_create_by!(annotation: annotation, user: users.fetch(username), body: body) do |improvement|
    improvement.created_at = seeded_at.(annotation.created_at, 3 + index % 4)
  end
end

# Votes from the persona accounts (never the guest, whose votes belong to
# visitors), so the like/dislike breakdown has something to show.
# [ likes, dislikes ] per article; comment votes are in the comments list.
article_votes = {
  "Rocket Engines" => [ 7, 1 ],
  "Specific Impulse" => [ 5, 0 ],
  "Electrical Engineering" => [ 4, 1 ],
  "Electromagnetism" => [ 6, 0 ],
  "JavaScript" => [ 3, 2 ],
  "Just-in-time compilation" => [ 4, 1 ],
  "Black Holes" => [ 8, 0 ],
  "Exoplanets" => [ 6, 1 ],
  "Quantum Entanglement" => [ 7, 1 ],
  "The Higgs Boson" => [ 5, 0 ],
  "Neuroplasticity" => [ 6, 0 ],
  "Plate Tectonics" => [ 5, 1 ],
  "The Greenhouse Effect" => [ 6, 2 ],
  "Ocean Acidification" => [ 5, 0 ],
  "CRISPR Gene Editing" => [ 7, 0 ],
  "mRNA Vaccines" => [ 6, 2 ],
  "Public-Key Cryptography" => [ 6, 0 ],
  "Lithium-Ion Batteries" => [ 5, 1 ]
}

article_votes.each_with_index do |(title, (likes, dislikes)), index|
  article = articles.fetch(title)
  cast_votes.(article, likes, dislikes, index)
end

comment_votes.each_with_index do |(comment, (likes, dislikes)), index|
  cast_votes.(comment, likes, dislikes, index)
end
