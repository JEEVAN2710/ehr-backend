import Navbar from '@/components/Navbar';
import HeroBanner from '@/components/HeroBanner';
import ShaderBackground from '@/components/ui/shader-background';
import SplitText from '@/components/ui/split-text';
import {
  Shield,
  Heart,
  Lock,
  Globe,
  Lightbulb,
  Target
} from 'lucide-react';

const About = () => {
  const values = [
    {
      icon: Lock,
      title: 'Security First',
      description: 'We prioritize the security and privacy of your medical data above all else. Every decision we make is guided by this principle.',
    },
    {
      icon: Heart,
      title: 'Patient-Centric',
      description: 'We believe patients should have complete control over their medical records. You own your data, and you decide who can access it.',
    },
    {
      icon: Lightbulb,
      title: 'Innovation',
      description: 'We leverage cutting-edge technologies like blockchain and NFC to create solutions that were previously impossible.',
    },
    {
      icon: Globe,
      title: 'Accessibility',
      description: 'We believe everyone deserves access to their medical history, regardless of location or technical expertise.',
    },
  ];

  return (
    <div className="min-h-screen bg-hero-gradient relative overflow-hidden">
      {/* Animated Shader Background */}
      <ShaderBackground opacity={0.6} />

      {/* Navbar */}
      <Navbar />

      {/* Hero Section */}
      <HeroBanner
        badgeIcon={Heart}
        badgeText="Our Story"
        titleLine1={
          <span className="whitespace-nowrap">
            <SplitText type="chars">Revolutionizing</SplitText>
          </span>
        }
        titleLine2={<SplitText type="words" delay={0.5} className="gradient-text">Healthcare Access</SplitText>}
        description={
          <SplitText type="lines" delay={1}>
            MediLocker was born from a simple frustration: the difficulty of managing and sharing medical records across different healthcare providers. We set out to create a solution that puts patients in complete control of their health data.
          </SplitText>
        }
      />

      {/* Mission Section */}
      <section className="relative py-16 px-4">
        <div className="container mx-auto">
          <div className="glass-card p-12 text-center">
            <Target className="w-12 h-12 text-primary mx-auto mb-6" />
            <h2 className="text-3xl font-display font-bold mb-4">
              <SplitText type="words" triggerOnScroll={true}>Our Mission</SplitText>
            </h2>
            <p className="text-lg text-muted-foreground max-w-3xl mx-auto">
              <SplitText type="lines" triggerOnScroll={true} delay={0.2}>
                To empower every individual with secure, instant access to their complete
                medical history, enabling better healthcare decisions and seamless coordination
                between patients and healthcare providers.
              </SplitText>
            </p>
          </div>
        </div>
      </section>

      {/* Values Section */}
      <section className="relative py-16 px-4">
        <div className="container mx-auto">
          <div className="text-center mb-12">
            <h2 className="text-3xl font-display font-bold mb-4">
              <SplitText type="words" triggerOnScroll={true}>Our Values</SplitText>
            </h2>
            <p className="text-muted-foreground max-w-2xl mx-auto">
              <SplitText type="lines" triggerOnScroll={true} delay={0.2}>
                These core principles guide everything we do at MediLocker.
              </SplitText>
            </p>
          </div>

          <div className="grid md:grid-cols-2 lg:grid-cols-4 gap-6">
            {values.map((value, index) => (
              <div
                key={value.title}
                className="glass-card p-6 text-center animate-slide-up"
                style={{ animationDelay: `${index * 0.1}s` }}
              >
                <div className="p-4 rounded-2xl bg-gradient-to-br from-primary/10 to-secondary/10 w-fit mx-auto mb-4">
                  <value.icon className="w-8 h-8 text-primary" />
                </div>
                <h3 className="text-lg font-display font-semibold mb-2">{value.title}</h3>
                <p className="text-sm text-muted-foreground">{value.description}</p>
              </div>
            ))}
          </div>
        </div>
      </section>

      {/* Footer */}
      <footer className="border-t border-border/50 py-8 px-4">
        <div className="container mx-auto">
          <div className="flex flex-col md:flex-row items-center justify-between gap-4">
            <div className="flex items-center gap-2">
              <div className="p-2 rounded-xl bg-gradient-to-br from-primary to-secondary">
                <Shield className="w-4 h-4 text-primary-foreground" />
              </div>
              <span className="font-display font-bold gradient-text">MediLocker</span>
            </div>
            <p className="text-sm text-muted-foreground">
              © 2024 MediLocker. All rights reserved.
            </p>
          </div>
        </div>
      </footer>
    </div>
  );
};

export default About;
