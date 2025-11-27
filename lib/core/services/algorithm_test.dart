// ignore_for_file: avoid_print

import 'dart:convert';
import 'dart:io';

// --- 1. MODELE DANYCH ---

class BreedSpecs {
  final int energyLevel;
  final int size;
  final int trainability;
  final int barkingLevel;
  final int groomingNeeds;
  final int coldTolerance;
  final int heatTolerance;
  final int kidsFriendly;
  final int independenceLevel;

  BreedSpecs({
    required this.energyLevel,
    required this.size,
    required this.trainability,
    required this.barkingLevel,
    required this.groomingNeeds,
    required this.coldTolerance,
    required this.heatTolerance,
    required this.kidsFriendly,
    required this.independenceLevel,
  });

  factory BreedSpecs.fromJson(Map<String, dynamic> json) {
    return BreedSpecs(
      energyLevel: json['energy_level'] ?? 3,
      size: json['size'] ?? 3,
      trainability: json['trainability'] ?? 3,
      barkingLevel: json['barking_level'] ?? 3,
      groomingNeeds: json['grooming_needs'] ?? 3,
      coldTolerance: json['cold_tolerance'] ?? 3,
      heatTolerance: json['heat_tolerance'] ?? 3,
      kidsFriendly: json['kids_friendly'] ?? 3,
      independenceLevel: json['independence_level'] ?? 3,
    );
  }
}

class Breed {
  final String id;
  final String name;
  final BreedSpecs specs;
  final List<String> tags;

  Breed({
    required this.id,
    required this.name,
    required this.specs,
    required this.tags,
  });

  factory Breed.fromJson(Map<String, dynamic> json) {
    return Breed(
      id: json['id'],
      name: json['name'],
      specs: BreedSpecs.fromJson(json['specs']),
      tags: List<String>.from(json['tags'] ?? []),
    );
  }
}

// --- 2. PROFIL UŻYTKOWNIKA (PERSONA) ---

class UserPreferences {
  final String name; // Nazwa persony
  final int activityLevel; // 1 (Kanapa) - 5 (Ultra maratończyk)
  final int livingSpace; // 1 (Kawalerka) - 5 (Farma)
  final int climate; // 1 (Bardzo gorąco) - 3 (Umiarkowanie) - 5 (Mroźno)
  final bool hasAllergy; // Czy ma alergię?
  final bool hasKids; // Czy ma dzieci?
  final int experience; // 1 (Nowicjusz) - 5 (Ekspert)

  UserPreferences({
    required this.name,
    required this.activityLevel,
    required this.livingSpace,
    required this.climate,
    this.hasAllergy = false,
    this.hasKids = false,
    required this.experience,
  });
}

class MatchResult {
  final Breed breed;
  final double score; // 0 - 100%
  final List<String> matchReasons; // Dlaczego pasuje?
  final List<String> warnings; // Na co uważać?

  MatchResult(this.breed, this.score, this.matchReasons, this.warnings);
}

// --- 3. SILNIK ALGORYTMU (TWOJE CORE IP) ---

class MatchEngine {
  List<Breed> allBreeds;

  MatchEngine(this.allBreeds);

  List<MatchResult> calculateMatches(UserPreferences user) {
    List<MatchResult> results = [];

    for (var breed in allBreeds) {
      // --- A. FILTRY TWARDE (Hard Constraints) ---
      // Jeśli tu warunek nie przejdzie, rasa odpada całkowicie.

      // 1. Alergia: Musi być hipoalergiczny
      if (user.hasAllergy && !breed.tags.contains('hypoallergenic')) {
        continue;
      }

      // 2. Mieszkanie: Duże psy odpadają w kawalerce (size > 2 dla livingSpace = 1)
      if (user.livingSpace == 1 && breed.specs.size > 3) {
        continue;
      }

      // 3. Mieszkanie: Psy z ogromną energią męczą się w kawalerce
      if (user.livingSpace == 1 && breed.specs.energyLevel >= 5) {
        continue;
      }

      // 4. Klimat: Psa zimnolubnego nie dajemy do gorącego klimatu
      if (user.climate == 1 && breed.specs.heatTolerance < 2) {
        continue; // Za gorąco dla tego psa
      }
      if (user.climate == 5 && breed.specs.coldTolerance < 2) {
        continue; // Za zimno dla tego psa
      }

      // --- B. PUNKTACJA (Weighted Scoring) ---
      // Im mniejsza różnica (delta), tym lepiej.

      double penalty = 0.0;
      List<String> reasons = [];
      List<String> warnings = [];

      // 1. Aktywność (Waga: 2.5 - Bardzo ważne)
      int deltaEnergy = (user.activityLevel - breed.specs.energyLevel)
          .abs();
      penalty += deltaEnergy * 2.5;
      if (deltaEnergy == 0) reasons.add("Idealny poziom energii");

      // 2. Doświadczenie vs Trudność szkolenia (Waga: 2.0)
      // Jeśli user jest nowicjuszem (1), a pies trudny (trainability 1-2), kara jest duża.
      if (user.experience < 3 && breed.specs.trainability < 3) {
        penalty += 15.0; // Duża kara za trudnego psa dla nowicjusza
        warnings.add("Rasa trudna dla początkującego");
      } else if (breed.specs.trainability >= 4) {
        reasons.add("Łatwy w ułożeniu");
      }

      // 3. Dzieci (Waga: 1.5)
      if (user.hasKids) {
        int deltaKids = (5 - breed.specs.kidsFriendly)
            .abs(); // Oczekujemy 5
        penalty += deltaKids * 2.0; // Kara za każdy punkt poniżej 5
        if (breed.specs.kidsFriendly < 3) {
          warnings.add("Ostrożnie przy dzieciach");
        }
      }

      // 4. Klimat dopasowanie (Waga: 1.0)
      if (user.climate >= 4) {
        // Zimno
        penalty += (5 - breed.specs.coldTolerance).abs() * 1.0;
      } else if (user.climate <= 2) {
        // Ciepło
        penalty += (5 - breed.specs.heatTolerance).abs() * 1.0;
      }

      // --- C. NORMALIZACJA WYNIKU ---
      // Zakładamy maksymalną akceptowalną karę np. 40 punktów.
      // Wynik = 100 - (penalty / maxPenalty * 100)

      double maxAcceptablePenalty = 35.0;
      double rawScore = 100 - ((penalty / maxAcceptablePenalty) * 100);

      // Clamp do 0-100%
      double finalScore = rawScore.clamp(0.0, 100.0);

      // Dodajemy tylko sensowne wyniki (>50%)
      if (finalScore > 50) {
        results.add(MatchResult(breed, finalScore, reasons, warnings));
      }
    }

    // Sortowanie: Najlepszy wynik na górze
    results.sort((a, b) => b.score.compareTo(a.score));
    return results.take(5).toList(); // Zwróć TOP 5
  }
}

// --- 4. MAIN: URUCHOMIENIE TESTÓW ---

void main() async {
  // 1. Wczytaj dane
  final file = File('breeds_data.json');
  if (!await file.exists()) {
    print("Błąd: Brak pliku breeds_data.json!");
    return;
  }
  final jsonString = await file.readAsString();
  final List<dynamic> jsonList = jsonDecode(jsonString);
  final breeds = jsonList.map((e) => Breed.fromJson(e)).toList();

  print(
    "Załadowano ${breeds.length} ras. Rozpoczynam testy algorytmu...\n",
  );

  final engine = MatchEngine(breeds);

  // --- DEFINICJA PERSON ---

  final persona1 = UserPreferences(
    name: "Leniwy Student w Kawalerce",
    activityLevel: 1, // Zero ruchu
    livingSpace: 1, // Kawalerka
    climate: 3, // Umiarkowany
    hasAllergy: false,
    hasKids: false,
    experience: 2,
  );

  final persona2 = UserPreferences(
    name: "Sportowiec w Górach",
    activityLevel: 5, // Ultra aktywny
    livingSpace: 4, // Dom
    climate: 5, // Zimno/Góry
    hasAllergy: false,
    hasKids: false,
    experience: 4,
  );

  final persona3 = UserPreferences(
    name: "Rodzina z Alergią",
    activityLevel: 3, // Średnio
    livingSpace: 3, // Dom/Duże mieszkanie
    climate: 3,
    hasAllergy: true, // KLUCZOWE
    hasKids: true, // KLUCZOWE
    experience: 2,
  );

  // --- URUCHOMIENIE ---

  runTest(engine, persona1);
  runTest(engine, persona2);
  runTest(engine, persona3);
}

void runTest(MatchEngine engine, UserPreferences user) {
  print("------------------------------------------------");
  print("TESTOWANIE PERSONY: ${user.name}");
  print(
    "Cechy: Aktywność: ${user.activityLevel}, Mieszkanie: ${user.livingSpace}, Alergia: ${user.hasAllergy}",
  );
  print("------------------------------------------------");

  final matches = engine.calculateMatches(user);

  if (matches.isEmpty) {
    print("BRAK PASUJĄCYCH RAS! (Sprawdź czy filtry nie są za ostre)");
  } else {
    for (var i = 0; i < matches.length; i++) {
      final m = matches[i];
      print(
        "#${i + 1} ${m.breed.name} - Dopasowanie: ${m.score.toStringAsFixed(1)}%",
      );
      if (m.matchReasons.isNotEmpty) {
        print("   👍 Plusy: ${m.matchReasons.join(', ')}");
      }
      if (m.warnings.isNotEmpty) {
        print("   ⚠️ Uwaga: ${m.warnings.join(', ')}");
      }
    }
  }
  print("\n");
}
