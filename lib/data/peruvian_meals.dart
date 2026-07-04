import '../models/meal.dart';

const peruvianMeals = <Meal>[
  Meal(
    id: 'peru-lomo-saltado',
    name: 'Lomo saltado',
    category: 'Plato principal',
    area: 'Perú',
    imageUrl: 'assets/images/lomo_saltado.png',
    ingredients: [
      '400 g de lomo de res en tiras',
      '1 cebolla roja en gajos',
      '2 tomates en gajos',
      '1 ají amarillo en tiras',
      '2 cucharadas de sillao',
      '1 cucharada de vinagre',
      'Culantro picado',
      'Papas fritas',
      'Arroz blanco cocido',
      'Sal, pimienta y aceite',
    ],
    instructions:
        'Sazona el lomo con sal y pimienta. Calienta muy bien un wok o sartén y sella la carne en porciones para conservar sus jugos. Retírala y, en la misma sartén, saltea rápidamente la cebolla, el tomate y el ají amarillo. Incorpora nuevamente la carne, agrega el sillao y el vinagre, y mezcla a fuego alto durante un minuto. Termina con culantro y sirve de inmediato con papas fritas y arroz blanco.',
  ),
  Meal(
    id: 'peru-ceviche',
    name: 'Ceviche peruano',
    category: 'Pescados y mariscos',
    area: 'Perú',
    imageUrl: 'assets/images/ceviche_peruano.png',
    ingredients: [
      '500 g de pescado blanco muy fresco en cubos',
      '10 limones',
      '1 cebolla roja en pluma fina',
      '1 ají limo picado',
      'Culantro picado',
      'Sal al gusto',
      'Camote cocido',
      'Choclo cocido',
      'Hojas de lechuga',
    ],
    instructions:
        'Mantén el pescado bien frío y colócalo en un recipiente limpio. Sazona con sal, añade el ají limo y el culantro. Exprime los limones sin presionar demasiado la cáscara y vierte el jugo sobre el pescado. Incorpora la cebolla roja, mezcla suavemente y rectifica la sal. Sirve inmediatamente acompañado de camote, choclo y lechuga. Usa pescado apto para consumo en crudo y conserva siempre la cadena de frío.',
  ),
];
