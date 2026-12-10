<?php

namespace Database\Seeders;

use App\Models\Game;
use App\Models\GameQuestion;
use Illuminate\Database\Seeder;

/**
 * Jeux de la version de démonstration : contenu bilingue (anglais / français)
 * sur des scientifiques noirs et l'histoire des sciences en Afrique.
 * Idempotent : relançable sans doublon (clé = slug).
 */
class GameSeeder extends Seeder
{
    private const TRUE_FALSE = [
        ['id' => 'true', 'en' => 'True', 'fr' => 'Vrai'],
        ['id' => 'false', 'en' => 'False', 'fr' => 'Faux'],
    ];

    public function run(): void
    {
        $quiz = Game::query()->updateOrCreate(['code' => 'quiz'], [
            'title_en' => 'Lightning True or False',
            'title_fr' => 'Vrai ou Faux éclair',
            'description_en' => '10 statements, 10 seconds each. Trust your instinct: the faster you answer, the more you score.',
            'description_fr' => '10 affirmations, 10 secondes chacune. Fiez-vous à votre instinct : plus vous répondez vite, plus vous marquez.',
            'seconds_per_question' => 10,
            'questions_per_session' => 10,
            'position' => 1,
            'status' => 'active',
        ]);

        $qcm = Game::query()->updateOrCreate(['code' => 'qcm'], [
            'title_en' => 'Science Challenge',
            'title_fr' => 'Défi Science',
            'description_en' => '10 multiple-choice questions, 4 answers each, 20 seconds to choose. Learn the story behind every answer.',
            'description_fr' => '10 questions à choix multiples, 4 réponses, 20 secondes pour choisir. Découvrez l\'histoire derrière chaque réponse.',
            'seconds_per_question' => 20,
            'questions_per_session' => 10,
            'position' => 2,
            'status' => 'active',
        ]);

        foreach ($this->trueFalse() as $i => [$slug, $en, $fr, $answer, $whyEn, $whyFr]) {
            $this->question($quiz, $slug, $i, $en, $fr, self::TRUE_FALSE, $answer ? 'true' : 'false', $whyEn, $whyFr);
        }
        foreach ($this->multipleChoice() as $i => [$slug, $en, $fr, $choices, $answer, $whyEn, $whyFr]) {
            $this->question($qcm, $slug, $i, $en, $fr, $choices, $answer, $whyEn, $whyFr);
        }
    }

    /** @param list<array{id: string, en: string, fr: string}> $choices */
    private function question(Game $game, string $slug, int $position, string $en, string $fr, array $choices, string $answer, string $whyEn, string $whyFr): void
    {
        GameQuestion::query()->updateOrCreate(['slug' => $slug], [
            'game_id' => $game->id,
            'prompt_en' => $en,
            'prompt_fr' => $fr,
            'choices' => $choices,
            'answer_id' => $answer,
            'explanation_en' => $whyEn,
            'explanation_fr' => $whyFr,
            'points' => 100,
            'position' => $position,
        ]);
    }

    /** @return list<array{0: string, 1: string, 2: string, 3: bool, 4: string, 5: string}> */
    private function trueFalse(): array
    {
        return [
            ['tf-oklo', 'Natural nuclear reactors that ran about 2 billion years ago were discovered in Gabon.', 'Des réacteurs nucléaires naturels, actifs il y a environ 2 milliards d\'années, ont été découverts au Gabon.', true,
                'True! The Oklo reactors, found in 1972 in the Haut-Ogooué province, are the only known natural nuclear reactors on Earth.', 'Vrai ! Les réacteurs d\'Oklo, découverts en 1972 dans le Haut-Ogooué, sont les seuls réacteurs nucléaires naturels connus sur Terre.'],
            ['tf-jemison', 'Mae Jemison became the first African American woman in space in 1992.', 'Mae Jemison est devenue la première femme afro-américaine dans l\'espace en 1992.', true,
                'True. She flew aboard the Space Shuttle Endeavour in September 1992.', 'Vrai. Elle a volé à bord de la navette Endeavour en septembre 1992.'],
            ['tf-johnson', 'Katherine Johnson\'s calculations helped send astronauts to the Moon.', 'Les calculs de Katherine Johnson ont aidé à envoyer des astronautes sur la Lune.', true,
                'True. The NASA mathematician computed trajectories for Mercury and Apollo missions, including Apollo 11.', 'Vrai. Cette mathématicienne de la NASA a calculé des trajectoires des missions Mercury et Apollo, dont Apollo 11.'],
            ['tf-carver', 'George Washington Carver invented peanut butter.', 'George Washington Carver a inventé le beurre de cacahuète.', false,
                'False! Peanut butter existed before him. Carver developed hundreds of uses for peanuts and promoted crop rotation to restore soils.', 'Faux ! Le beurre de cacahuète existait avant lui. Carver a trouvé des centaines d\'usages de l\'arachide et promu la rotation des cultures.'],
            ['tf-ishango', 'The Ishango bone, possibly one of the oldest mathematical objects, was found in Egypt.', 'L\'os d\'Ishango, peut-être l\'un des plus anciens objets mathématiques, a été trouvé en Égypte.', false,
                'False. It was found at Ishango, in today\'s Democratic Republic of the Congo, and is about 20,000 years old.', 'Faux. Il a été trouvé à Ishango, dans l\'actuelle République démocratique du Congo, et date d\'environ 20 000 ans.'],
            ['tf-drew', 'Charles Drew pioneered the storage of blood plasma and large-scale blood banks.', 'Charles Drew a été un pionnier de la conservation du plasma et des grandes banques de sang.', true,
                'True. His methods saved countless lives during the Second World War.', 'Vrai. Ses méthodes ont sauvé d\'innombrables vies pendant la Seconde Guerre mondiale.'],
            ['tf-maathai', 'Wangari Maathai won the Nobel Prize in Physics.', 'Wangari Maathai a reçu le prix Nobel de physique.', false,
                'False. She received the 2004 Nobel Peace Prize, the first African woman to do so, for her environmental work.', 'Faux. Elle a reçu le prix Nobel de la paix en 2004, première Africaine à l\'obtenir, pour son action environnementale.'],
            ['tf-mpemba', 'The Mpemba effect, where hot water can sometimes freeze faster than cold water, is named after a Tanzanian student.', 'L\'effet Mpemba, où l\'eau chaude peut parfois geler plus vite que l\'eau froide, porte le nom d\'un élève tanzanien.', true,
                'True. Erasto Mpemba noticed it in the 1960s while making ice cream at school.', 'Vrai. Erasto Mpemba l\'a remarqué dans les années 1960 en préparant des glaces à l\'école.'],
            ['tf-morgan', 'Garrett Morgan patented a three-position traffic signal.', 'Garrett Morgan a breveté un feu de circulation à trois positions.', true,
                'True. His 1923 patent added a warning position to stop cars safely.', 'Vrai. Son brevet de 1923 ajoutait une position d\'avertissement pour arrêter les voitures en sécurité.'],
            ['tf-bath', 'Patricia Bath invented a laser device used in cataract surgery.', 'Patricia Bath a inventé un appareil laser utilisé pour opérer la cataracte.', true,
                'True. Her Laserphaco Probe made her the first African American woman doctor to receive a medical patent.', 'Vrai. Sa sonde Laserphaco a fait d\'elle la première femme médecin afro-américaine à obtenir un brevet médical.'],
            ['tf-west', 'Gladys West\'s mathematical work was essential to the invention of the telephone.', 'Les travaux mathématiques de Gladys West ont été essentiels à l\'invention du téléphone.', false,
                'False. Her models of the shape of the Earth were key to the development of GPS.', 'Faux. Ses modèles de la forme de la Terre ont été essentiels au développement du GPS.'],
            ['tf-ball', 'Alice Ball developed an injectable treatment for leprosy in the 1910s.', 'Alice Ball a mis au point un traitement injectable contre la lèpre dans les années 1910.', true,
                'True. The "Ball method" remained the best treatment for leprosy for decades.', 'Vrai. La « méthode Ball » est restée le meilleur traitement de la lèpre pendant des décennies.'],
        ];
    }

    /** @return list<array{0: string, 1: string, 2: string, 3: list<array{id: string, en: string, fr: string}>, 4: string, 5: string, 6: string}> */
    private function multipleChoice(): array
    {
        $c = fn (array ...$pairs): array => array_map(
            fn (int $i, array $p): array => ['id' => chr(97 + $i), 'en' => $p[0], 'fr' => $p[1]],
            array_keys($pairs),
            $pairs,
        );

        return [
            ['mc-oklo', 'Which country is home to the only known natural nuclear reactors?', 'Quel pays abrite les seuls réacteurs nucléaires naturels connus ?',
                $c(['Cameroon', 'Cameroun'], ['Gabon', 'Gabon'], ['Nigeria', 'Nigeria'], ['Kenya', 'Kenya']), 'b',
                'Gabon! The Oklo reactors ran on their own about 2 billion years ago.', 'Le Gabon ! Les réacteurs d\'Oklo ont fonctionné seuls il y a environ 2 milliards d\'années.'],
            ['mc-jemison', 'Aboard which space shuttle did Mae Jemison fly in 1992?', 'À bord de quelle navette Mae Jemison a-t-elle volé en 1992 ?',
                $c(['Challenger', 'Challenger'], ['Columbia', 'Columbia'], ['Endeavour', 'Endeavour'], ['Discovery', 'Discovery']), 'c',
                'Endeavour, on mission STS-47.', 'Endeavour, pour la mission STS-47.'],
            ['mc-johnson', 'Katherine Johnson checked the orbital calculations for which astronaut\'s 1962 flight?', 'Katherine Johnson a vérifié les calculs d\'orbite du vol de quel astronaute en 1962 ?',
                $c(['Neil Armstrong', 'Neil Armstrong'], ['John Glenn', 'John Glenn'], ['Buzz Aldrin', 'Buzz Aldrin'], ['Yuri Gagarin', 'Youri Gagarine']), 'b',
                'John Glenn asked for her to check the computer\'s numbers before his Friendship 7 orbit.', 'John Glenn a demandé qu\'elle vérifie les calculs de l\'ordinateur avant son vol en orbite sur Friendship 7.'],
            ['mc-drew', 'Charles Drew is best known for his work on…', 'Charles Drew est surtout connu pour ses travaux sur…',
                $c(['vaccines', 'les vaccins'], ['X-rays', 'les rayons X'], ['blood banks', 'les banques de sang'], ['anaesthesia', 'l\'anesthésie']), 'c',
                'He developed ways to store plasma and organised large blood banks.', 'Il a mis au point la conservation du plasma et organisé de grandes banques de sang.'],
            ['mc-maathai', 'Which movement did Wangari Maathai found in Kenya?', 'Quel mouvement Wangari Maathai a-t-elle fondé au Kenya ?',
                $c(['The Green Belt Movement', 'Le Mouvement de la ceinture verte'], ['The Red Cross', 'La Croix-Rouge'], ['Earth Day', 'Le Jour de la Terre'], ['Greenpeace', 'Greenpeace']), 'a',
                'The Green Belt Movement has planted tens of millions of trees.', 'Le Mouvement de la ceinture verte a planté des dizaines de millions d\'arbres.'],
            ['mc-ishango', 'Where was the Ishango bone discovered?', 'Où l\'os d\'Ishango a-t-il été découvert ?',
                $c(['Egypt', 'Égypte'], ['Ethiopia', 'Éthiopie'], ['South Africa', 'Afrique du Sud'], ['DR Congo', 'RD Congo']), 'd',
                'Near Lake Edward, in the Democratic Republic of the Congo.', 'Près du lac Édouard, en République démocratique du Congo.'],
            ['mc-morgan', 'Which invention is Garrett Morgan known for?', 'Pour quelle invention Garrett Morgan est-il connu ?',
                $c(['The telephone', 'Le téléphone'], ['A three-position traffic signal', 'Un feu de circulation à trois positions'], ['The radio', 'La radio'], ['The light bulb', 'L\'ampoule électrique']), 'b',
                'He also invented a safety hood, an early gas mask.', 'Il a aussi inventé une cagoule de sécurité, ancêtre du masque à gaz.'],
            ['mc-latimer', 'What did Lewis Latimer improve?', 'Qu\'a amélioré Lewis Latimer ?',
                $c(['The carbon filament of light bulbs', 'Le filament de carbone des ampoules'], ['The steam engine', 'La machine à vapeur'], ['The printing press', 'L\'imprimerie'], ['The compass', 'La boussole']), 'a',
                'His process made carbon filaments last much longer.', 'Son procédé a rendu les filaments de carbone bien plus durables.'],
            ['mc-west', 'Gladys West\'s work was key to the development of…', 'Les travaux de Gladys West ont été essentiels au développement…',
                $c(['the Internet', 'd\'Internet'], ['television', 'de la télévision'], ['GPS', 'du GPS'], ['mobile phones', 'des téléphones mobiles']), 'c',
                'She modelled the exact shape of the Earth, which GPS relies on.', 'Elle a modélisé la forme exacte de la Terre, dont dépend le GPS.'],
            ['mc-williams', 'In 1893, Daniel Hale Williams performed one of the first successful…', 'En 1893, Daniel Hale Williams a réussi l\'une des premières…',
                $c(['heart transplants', 'greffes du cœur'], ['open-heart surgeries', 'opérations à cœur ouvert'], ['kidney transplants', 'greffes de rein'], ['cataract surgeries', 'opérations de la cataracte']), 'b',
                'He repaired the lining around a patient\'s heart in Chicago.', 'Il a réparé l\'enveloppe du cœur d\'un patient à Chicago.'],
            ['mc-emeagwali', 'Nigerian scientist Philip Emeagwali won the 1989 Gordon Bell Prize in which field?', 'Le scientifique nigérian Philip Emeagwali a reçu le prix Gordon Bell 1989 dans quel domaine ?',
                $c(['Genetics', 'La génétique'], ['Astronomy', 'L\'astronomie'], ['Parallel computing', 'Le calcul parallèle'], ['Chemistry', 'La chimie']), 'c',
                'He used thousands of processors working together to simulate oil reservoirs.', 'Il a fait travailler ensemble des milliers de processeurs pour simuler des gisements de pétrole.'],
            ['mc-ball', 'Alice Ball developed the first effective treatment for…', 'Alice Ball a mis au point le premier traitement efficace contre…',
                $c(['malaria', 'le paludisme'], ['tuberculosis', 'la tuberculose'], ['polio', 'la polio'], ['leprosy', 'la lèpre']), 'd',
                'Her injectable extract of chaulmoogra oil was used for decades.', 'Son extrait injectable d\'huile de chaulmoogra a été utilisé pendant des décennies.'],
        ];
    }
}
