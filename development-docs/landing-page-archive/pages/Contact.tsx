import { useState } from 'react';
import Navbar from '@/components/Navbar';
import HeroBanner from '@/components/HeroBanner';
import ShaderBackground from '@/components/ui/shader-background';
import SplitText from '@/components/ui/split-text';
import { Button } from '@/components/ui/button';
import { Input } from '@/components/ui/input';
import { Label } from '@/components/ui/label';
import { Textarea } from '@/components/ui/textarea';
import {
  Shield,
  Mail,
  Phone,
  MapPin,
  Send,
  MessageCircle,
  Clock,
  CheckCircle
} from 'lucide-react';
import { toast } from 'sonner';

const Contact = () => {
  const [formData, setFormData] = useState({
    name: '',
    email: '',
    subject: '',
    message: '',
  });
  const [isSubmitting, setIsSubmitting] = useState(false);

  const handleSubmit = (e: React.FormEvent) => {
    e.preventDefault();
    setIsSubmitting(true);

    const { name, email, subject, message } = formData;

    // Create mailto link
    const mailtoLink = `mailto:m9414315@gmail.com?subject=${encodeURIComponent(subject)}&body=${encodeURIComponent(
      `Name: ${name}\nEmail: ${email}\n\nMessage:\n${message}`
    )}`;

    // Open email client
    window.location.href = mailtoLink;

    toast.success('Opening email client to send message...');

    // Optional: clear form
    // setFormData({ name: '', email: '', subject: '', message: '' });
    setIsSubmitting(false);
  };

  const contactInfo = [
    {
      icon: Mail,
      title: 'Email',
      value: 'm9414315@gmail.com',
      description: 'For general inquiries',
    },
    {
      icon: Phone,
      title: 'Phone',
      value: '7506100140',
      description: 'Mon-Fri 9am-6pm IST',
    },
    {
      icon: MapPin,
      title: 'Address',
      value: 'Navi Mumbai Kharghar',
      description: 'Maharashtra, India',
    },
    {
      icon: Clock,
      title: 'Support Hours',
      value: '24/7 Support',
      description: 'Emergency assistance available',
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
        badgeIcon={MessageCircle}
        badgeText="Get In Touch"
        titleLine1={<SplitText type="chars">We'd Love to</SplitText>}
        titleLine2={<SplitText type="words" delay={0.5} className="gradient-text">Hear From You</SplitText>}
        description={
          <SplitText type="lines" delay={1}>
            Have questions about MediLocker? Need help with your account? Our team is here to help you 24/7.
          </SplitText>
        }
        centered={true}
      />

      {/* Contact Section */}
      <section className="relative py-16 px-4">
        <div className="container mx-auto">
          <div className="grid lg:grid-cols-2 gap-12">
            {/* Contact Form */}
            <div className="glass-card p-8 animate-slide-up">
              <h2 className="text-2xl font-display font-bold mb-6">
                <SplitText type="words" triggerOnScroll={true}>Send us a Message</SplitText>
              </h2>

              <form onSubmit={handleSubmit} className="space-y-6">
                <div className="grid md:grid-cols-2 gap-4">
                  <div className="space-y-2">
                    <Label htmlFor="name">Full Name</Label>
                    <Input
                      id="name"
                      placeholder="John Doe"
                      value={formData.name}
                      onChange={(e) => setFormData({ ...formData, name: e.target.value })}
                      required
                    />
                  </div>
                  <div className="space-y-2">
                    <Label htmlFor="email">Email</Label>
                    <Input
                      id="email"
                      type="email"
                      placeholder="john@example.com"
                      value={formData.email}
                      onChange={(e) => setFormData({ ...formData, email: e.target.value })}
                      required
                    />
                  </div>
                </div>

                <div className="space-y-2">
                  <Label htmlFor="subject">Subject</Label>
                  <Input
                    id="subject"
                    placeholder="How can we help?"
                    value={formData.subject}
                    onChange={(e) => setFormData({ ...formData, subject: e.target.value })}
                    required
                  />
                </div>

                <div className="space-y-2">
                  <Label htmlFor="message">Message</Label>
                  <Textarea
                    id="message"
                    placeholder="Tell us more about your inquiry..."
                    className="min-h-[150px]"
                    value={formData.message}
                    onChange={(e) => setFormData({ ...formData, message: e.target.value })}
                    required
                  />
                </div>

                <Button type="submit" variant="hero" className="w-full" disabled={isSubmitting}>
                  {isSubmitting ? (
                    'Sending...'
                  ) : (
                    <>
                      <Send className="w-4 h-4 mr-2" />
                      Send Message
                    </>
                  )}
                </Button>
              </form>
            </div>

            {/* Contact Info */}
            <div className="space-y-6">
              <h2 className="text-2xl font-display font-bold mb-6">
                <SplitText type="words" triggerOnScroll={true}>Contact Information</SplitText>
              </h2>

              <div className="grid sm:grid-cols-2 gap-4">
                {contactInfo.map((info, index) => (
                  <div
                    key={info.title}
                    className="glass-card p-6 animate-slide-up"
                    style={{ animationDelay: `${index * 0.1}s` }}
                  >
                    <div className="p-3 rounded-xl bg-primary/20 w-fit mb-4">
                      <info.icon className="w-6 h-6 text-primary" />
                    </div>
                    <h3 className="font-semibold mb-1">{info.title}</h3>
                    <p className="text-foreground">{info.value}</p>
                    <p className="text-sm text-muted-foreground">{info.description}</p>
                  </div>
                ))}
              </div>

              {/* FAQ Quick Links */}
              <div className="glass-card p-6 mt-8">
                <h3 className="font-display font-semibold mb-4">Frequently Asked</h3>
                <div className="space-y-3">
                  {[
                    'How do I reset my password?',
                    'How do I share my records with a doctor?',
                    'What happens after the 15-day upload window?',
                    'Is my data really secure?',
                  ].map((question) => (
                    <div key={question} className="flex items-center gap-3 text-sm text-muted-foreground hover:text-foreground transition-colors cursor-pointer">
                      <CheckCircle className="w-4 h-4 text-primary flex-shrink-0" />
                      <span>{question}</span>
                    </div>
                  ))}
                </div>
              </div>
            </div>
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

export default Contact;
