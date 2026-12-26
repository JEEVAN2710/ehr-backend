import React from 'react';
import { LucideIcon } from 'lucide-react';
import GlowOrb from './3d/GlowOrb';

interface HeroBannerProps {
    badgeIcon: LucideIcon;
    badgeText: string;
    titleLine1: React.ReactNode;
    titleLine2?: React.ReactNode;
    description: React.ReactNode;
    actions?: React.ReactNode;
    sideContent?: React.ReactNode;
    centered?: boolean;
}

const HeroBanner: React.FC<HeroBannerProps> = ({
    badgeIcon: BadgeIcon,
    badgeText,
    titleLine1,
    titleLine2,
    description,
    actions,
    sideContent,
    centered = false,
}) => {
    const [isLargeScreen, setIsLargeScreen] = React.useState(false);

    React.useEffect(() => {
        const checkScreenSize = () => {
            setIsLargeScreen(window.innerWidth >= 1024);
        };
        checkScreenSize();
        window.addEventListener('resize', checkScreenSize);
        return () => window.removeEventListener('resize', checkScreenSize);
    }, []);

    return (
        <section className={`relative pt-40 pb-24 px-4 overflow-hidden ${centered ? 'text-center' : ''}`}>
            {/* Background Elements */}
            <div className="absolute inset-0 -z-10">
                <GlowOrb color="teal" size="xl" className={`top-20 ${centered ? 'left-1/4' : '-left-40'} opacity-30`} />
                <GlowOrb color="purple" size="lg" className={`bottom-0 ${centered ? 'right-1/4' : 'right-0'} opacity-20`} />
            </div>

            <div className="container mx-auto relative z-10">
                <div className={centered ? 'max-w-4xl mx-auto' : 'grid lg:grid-cols-2 gap-12 place-items-start'}>
                    {/* Main Content */}
                    <div className={`space-y-8 animate-slide-up w-full ${centered ? 'flex flex-col items-center text-center' : 'flex flex-col items-start text-left'}`}>
                        {/* Badge */}
                        <div className="inline-flex items-center gap-2 px-4 py-2 rounded-full glass-card border border-primary/30">
                            <BadgeIcon className="w-4 h-4 text-primary" />
                            <span className="text-sm text-muted-foreground">{badgeText}</span>
                        </div>

                        {/* Title */}
                        <h1 className={`text-6xl md:text-7xl lg:text-8xl font-display font-bold flex flex-col ${centered ? 'items-center' : 'items-start'}`}>
                            <span>{titleLine1}</span>
                            {titleLine2 && (
                                <span className="mt-2 md:mt-3 lg:mt-4 leading-none">
                                    {titleLine2}
                                </span>
                            )}
                        </h1>

                        {/* Description */}
                        <p className={`text-2xl text-muted-foreground leading-relaxed ${centered ? 'max-w-2xl' : 'max-w-xl'}`}>
                            {description}
                        </p>

                        {/* Actions Slot */}
                        {actions && (
                            <div className={`flex flex-wrap gap-4 ${centered ? 'justify-center' : 'justify-start'}`}>
                                {actions}
                            </div>
                        )}
                    </div>

                    {/* Side Content / Visuals Side */}
                    {!centered && isLargeScreen && sideContent && (
                        <div className="relative h-[400px]">
                            {sideContent}
                        </div>
                    )}
                </div>
            </div>
        </section>
    );
};

export default HeroBanner;
