import Navbar from '@/components/Navbar';
import HeroBanner from '@/components/HeroBanner';
import FloatingIcon from '@/components/3d/FloatingIcon';
import ShaderBackground from '@/components/ui/shader-background';
import SplitText from '@/components/ui/split-text';
import {
  Shield,
  FileText,
  Share2,
  Download,
  Lock,
  Smartphone,
  Fingerprint,
  Database,
  Clock,
  Zap,
  Globe
} from 'lucide-react';

const Features = () => {
  const features = [
    {
      icon: FileText,
      title: 'Secure Document Storage',
      description: 'Store all your medical records, prescriptions, lab reports, and imaging files in one secure location. Our encrypted storage ensures your data is always protected.',
      color: 'teal',
    },
    {
      icon: Share2,
      title: 'NFC-Enabled Sharing',
      description: 'Share your medical history instantly with healthcare providers using NFC technology. Simply tap your MediCard and approve access requests.',
      color: 'purple',
    },
    {
      icon: Lock,
      title: 'Blockchain Security',
      description: 'Your records are encrypted and stored on blockchain technology, making them completely tamper-proof. Only you control who can access your information.',
      color: 'coral',
    },
    {
      icon: Clock,
      title: '15-Day Upload Window',
      description: 'New users have a 15-day window to upload existing medical records. This prevents document fraud and ensures authenticity of your medical history.',
      color: 'teal',
    },
    {
      icon: Fingerprint,
      title: 'Biometric Authentication',
      description: 'Secure your account with biometric authentication. Use fingerprint or face recognition for quick and secure access to your medical locker.',
      color: 'purple',
    },
    {
      icon: Download,
      title: 'Easy Downloads',
      description: 'Download your records anytime, anywhere. Export in multiple formats including PDF, JPEG, and DICOM for imaging files.',
      color: 'coral',
    },
    {
      icon: Smartphone,
      title: 'Mobile Access',
      description: 'Access your medical locker from any device. Our responsive design ensures a seamless experience on desktop, tablet, and mobile.',
      color: 'teal',
    },
    {
      icon: Database,
      title: 'Organized Categories',
      description: 'Automatically categorize your records into prescriptions, lab reports, imaging, vaccination records, and more for easy retrieval.',
      color: 'purple',
    },
    {
      icon: Zap,
      title: 'Real-time Updates',
      description: 'Receive instant notifications when new records are uploaded by healthcare providers. Stay informed about your health journey.',
      color: 'coral',
    },
    {
      icon: Globe,
      title: 'Universal Access',
      description: 'Access your records from anywhere in the world. Perfect for travelers or those receiving care from multiple providers.',
      color: 'teal',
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
        badgeIcon={Shield}
        badgeText="Comprehensive Feature Set"
        titleLine1={<SplitText type="chars">Powerful Features for</SplitText>}
        titleLine2={<SplitText type="words" delay={0.5} className="gradient-text">Complete Control</SplitText>}
        description={
          <SplitText type="lines" delay={1}>
            MediLocker combines cutting-edge security with intuitive design to give you complete control over your medical records.
          </SplitText>
        }
        centered={true}
      />

      <div className="container mx-auto text-center -mt-10 mb-10">
        {/* Floating Icons */}
        <div className="relative h-32">
          <FloatingIcon color="teal" size="md" delay={0} className="top-0 left-1/4">
            <FileText className="w-6 h-6 text-primary" />
          </FloatingIcon>
          <FloatingIcon color="purple" size="sm" delay={0.5} className="top-4 right-1/3">
            <Lock className="w-5 h-5 text-secondary" />
          </FloatingIcon>
          <FloatingIcon color="coral" size="md" delay={1} className="top-0 right-1/4">
            <Shield className="w-6 h-6 text-accent" />
          </FloatingIcon>
        </div>
      </div>

      {/* Features Grid */}
      <section className="relative py-16 px-4">
        <div className="container mx-auto">
          <div className="grid md:grid-cols-2 lg:grid-cols-3 gap-6">
            {features.map((feature, index) => (
              <div
                key={feature.title}
                className="glass-card p-6 hover:glow-teal transition-all duration-300 group animate-slide-up"
                style={{ animationDelay: `${index * 0.05}s` }}
              >
                <div className={`p-3 rounded-xl w-fit mb-4 bg-gradient-to-br ${feature.color === 'teal' ? 'from-primary/20 to-primary/5' :
                  feature.color === 'purple' ? 'from-secondary/20 to-secondary/5' :
                    'from-accent/20 to-accent/5'
                  }`}>
                  <feature.icon className={`w-6 h-6 ${feature.color === 'teal' ? 'text-primary' :
                    feature.color === 'purple' ? 'text-secondary' :
                      'text-accent'
                    }`} />
                </div>
                <h3 className="text-lg font-display font-semibold mb-2 group-hover:gradient-text transition-all">
                  {feature.title}
                </h3>
                <p className="text-sm text-muted-foreground">
                  {feature.description}
                </p>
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

export default Features;
